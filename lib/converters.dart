import 'dart:convert';
import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:toml/toml.dart';
import 'package:yaml/yaml.dart';

enum TextUtilityKind { base64, url }

enum JsonYamlDirection { jsonToYaml, yamlToJson }

enum JsonTomlDirection { jsonToToml, tomlToJson }

enum EpochUnit { automatic, seconds, milliseconds }

enum CryptoKeyFormat { text, hex }

enum AesKeyLength { bits128, bits192, bits256 }

String encodeUtilityText(TextUtilityKind kind, String value) {
  return switch (kind) {
    TextUtilityKind.base64 => base64.encode(utf8.encode(value)),
    TextUtilityKind.url => Uri.encodeComponent(value),
  };
}

String decodeUtilityText(TextUtilityKind kind, String value) {
  return switch (kind) {
    TextUtilityKind.base64 => utf8.decode(base64.decode(value.trim())),
    TextUtilityKind.url => Uri.decodeComponent(value),
  };
}

/// A single decoded query parameter from a URL or query string.
class UrlParameter {
  const UrlParameter(this.name, this.value, {this.hasValue = true});

  final String name;

  /// The decoded value, or an empty string when the parameter has none.
  final String value;

  /// Whether the parameter was written with an `=` (e.g. `?flag=` vs `?flag`).
  final bool hasValue;
}

/// The result of splitting a URL or bare query string into its parts.
class ParsedUrl {
  const ParsedUrl({
    required this.input,
    required this.base,
    required this.scheme,
    required this.host,
    required this.port,
    required this.path,
    required this.fragment,
    required this.parameters,
    required this.isFullUrl,
  });

  /// The trimmed input that was parsed.
  final String input;

  /// Everything before the query string and fragment, e.g.
  /// `https://example.com/search`. Empty for a bare query string.
  final String base;

  final String scheme;
  final String host;
  final int? port;
  final String path;
  final String fragment;

  /// Query parameters in order of appearance, duplicates included.
  final List<UrlParameter> parameters;

  /// Whether the input was a full URL (with a scheme) rather than a
  /// bare query string or path.
  final bool isFullUrl;

  /// The parameters re-encoded as a query string, without a leading `?`.
  String get queryString => parameters
      .map(
        (parameter) => parameter.hasValue
            ? '${Uri.encodeQueryComponent(parameter.name)}='
                  '${Uri.encodeQueryComponent(parameter.value)}'
            : Uri.encodeQueryComponent(parameter.name),
      )
      .join('&');
}

/// Parses a full URL, a path with a query string, or a bare query string
/// (with or without a leading `?`) into its components and parameters.
///
/// Parameter names and values are decoded (`+` becomes a space and `%XX`
/// sequences are decoded), and repeated names are kept as separate entries.
ParsedUrl parseUrlParameters(String rawInput) {
  final input = rawInput.trim();
  if (input.isEmpty) {
    throw const FormatException('Paste a URL or query string to parse.');
  }

  final isFullUrl =
      RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(input) ||
      input.startsWith('//');

  if (isFullUrl) {
    final Uri uri;
    try {
      uri = Uri.parse(input);
    } on FormatException {
      throw const FormatException('Enter a valid URL or query string.');
    }
    return ParsedUrl(
      input: input,
      base: _baseBeforeQuery(input),
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path,
      fragment: uri.fragment,
      parameters: _parametersFromQuery(uri.query),
      isFullUrl: true,
    );
  }

  var rest = input;
  var fragment = '';
  final hashIndex = rest.indexOf('#');
  if (hashIndex >= 0) {
    fragment = rest.substring(hashIndex + 1);
    rest = rest.substring(0, hashIndex);
  }

  final queryIndex = rest.indexOf('?');
  final path = queryIndex >= 0 ? rest.substring(0, queryIndex) : '';
  final query = queryIndex >= 0 ? rest.substring(queryIndex + 1) : rest;

  return ParsedUrl(
    input: input,
    base: path,
    scheme: '',
    host: '',
    port: null,
    path: path,
    fragment: _decodeFragment(fragment),
    parameters: _parametersFromQuery(query),
    isFullUrl: false,
  );
}

/// Groups parameters by name as JSON, turning repeated names into arrays.
String urlParametersToJson(List<UrlParameter> parameters) {
  final grouped = <String, Object>{};
  for (final parameter in parameters) {
    final existing = grouped[parameter.name];
    if (existing == null) {
      grouped[parameter.name] = parameter.value;
    } else if (existing is List<String>) {
      existing.add(parameter.value);
    } else {
      grouped[parameter.name] = [existing as String, parameter.value];
    }
  }
  return const JsonEncoder.withIndent('  ').convert(grouped);
}

String _baseBeforeQuery(String input) {
  var end = input.length;
  final queryIndex = input.indexOf('?');
  if (queryIndex >= 0 && queryIndex < end) end = queryIndex;
  final hashIndex = input.indexOf('#');
  if (hashIndex >= 0 && hashIndex < end) end = hashIndex;
  return input.substring(0, end);
}

List<UrlParameter> _parametersFromQuery(String query) {
  if (query.isEmpty) return const [];
  final parameters = <UrlParameter>[];
  for (final pair in query.split('&')) {
    if (pair.isEmpty) continue;
    final equalsIndex = pair.indexOf('=');
    if (equalsIndex < 0) {
      parameters.add(
        UrlParameter(_decodeQueryComponent(pair), '', hasValue: false),
      );
    } else {
      parameters.add(
        UrlParameter(
          _decodeQueryComponent(pair.substring(0, equalsIndex)),
          _decodeQueryComponent(pair.substring(equalsIndex + 1)),
        ),
      );
    }
  }
  return parameters;
}

String _decodeQueryComponent(String value) {
  try {
    return Uri.decodeQueryComponent(value);
  } on ArgumentError {
    throw FormatException(
      'Invalid percent-encoding in query parameter "$value".',
    );
  } on FormatException {
    throw FormatException(
      'Invalid percent-encoding in query parameter "$value".',
    );
  }
}

/// Converts a JSON document to YAML.
///
/// Throws a [FormatException] when [input] is not valid JSON.
String jsonToYaml(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('Paste JSON to convert.');
  }
  final Object? value;
  try {
    value = jsonDecode(trimmed);
  } on FormatException catch (error) {
    throw FormatException('Invalid JSON: ${error.message}');
  }
  return _yamlDocument(value);
}

/// Converts a YAML document to pretty-printed JSON.
///
/// Throws a [FormatException] when [input] is not valid YAML, or when it
/// contains values JSON cannot represent (such as YAML timestamps).
String yamlToJson(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('Paste YAML to convert.');
  }
  final Object? parsed;
  try {
    parsed = loadYaml(trimmed);
  } on YamlException catch (error) {
    throw FormatException('Invalid YAML: ${error.message}');
  }
  final normalized = _normalizeForJson(parsed);
  return const JsonEncoder.withIndent('  ').convert(normalized);
}

/// Converts YAML node types from the `yaml` package into plain Dart values
/// that `dart:convert` can encode, stringifying non-string map keys.
Object? _normalizeForJson(Object? value) {
  return switch (value) {
    YamlMap() => <String, Object?>{
      for (final entry in value.entries)
        _jsonKey(entry.key): _normalizeForJson(entry.value),
    },
    YamlList() => [for (final item in value) _normalizeForJson(item)],
    DateTime() => throw FormatException(
      'YAML timestamps cannot be represented in JSON; quote the value to keep it as text.',
    ),
    _ => value,
  };
}

String _jsonKey(Object? key) {
  return switch (key) {
    String() => key,
    int() || double() || bool() => key.toString(),
    null => 'null',
    _ => throw FormatException(
      'YAML map keys must be scalars to convert to JSON.',
    ),
  };
}

String _yamlDocument(Object? value) {
  final buffer = StringBuffer();
  _writeYamlValue(buffer, value, 0, isRoot: true);
  return buffer.toString();
}

void _writeYamlValue(
  StringBuffer buffer,
  Object? value,
  int indent, {
  bool isRoot = false,
}) {
  final pad = '  ' * indent;
  switch (value) {
    case Map():
      if (value.isEmpty) {
        buffer.writeln('${isRoot ? '' : pad}{}');
        return;
      }
      for (final entry in value.entries) {
        final key = _yamlScalar(entry.key.toString(), isKey: true);
        final child = entry.value;
        if (child is Map && child.isNotEmpty) {
          buffer.writeln('$pad$key:');
          _writeYamlValue(buffer, child, indent + 1);
        } else if (child is List && child.isNotEmpty) {
          buffer.writeln('$pad$key:');
          _writeYamlValue(buffer, child, indent + 1);
        } else {
          buffer.writeln('$pad$key: ${_yamlInline(child)}');
        }
      }
    case List():
      if (value.isEmpty) {
        buffer.writeln('${isRoot ? '' : pad}[]');
        return;
      }
      for (final item in value) {
        if (item is Map && item.isNotEmpty) {
          final nested = StringBuffer();
          _writeYamlValue(nested, item, indent + 1);
          final lines = nested.toString().split('\n');
          buffer.writeln('$pad- ${lines.first.trimLeft()}');
          for (final line in lines.skip(1)) {
            if (line.isNotEmpty) buffer.writeln(line);
          }
        } else if (item is List && item.isNotEmpty) {
          buffer.writeln('$pad-');
          _writeYamlValue(buffer, item, indent + 1);
        } else {
          buffer.writeln('$pad- ${_yamlInline(item)}');
        }
      }
    default:
      buffer.writeln('${isRoot ? '' : pad}${_yamlInline(value)}');
  }
}

String _yamlInline(Object? value) {
  return switch (value) {
    null => 'null',
    bool() => value ? 'true' : 'false',
    int() => value.toString(),
    double() => _yamlDouble(value),
    String() => _yamlScalar(value),
    Map() => '{}',
    List() => '[]',
    _ => _yamlScalar(value.toString()),
  };
}

String _yamlDouble(double value) {
  if (value.isNaN) return '.nan';
  if (value.isInfinite) return value > 0 ? '.inf' : '-.inf';
  var text = value.toString();
  if (!text.contains('.') && !text.contains('e') && !text.contains('E')) {
    text = '$text.0';
  }
  return text;
}

final _yamlPlainForbiddenStart = RegExp(r'''^[-?:,[\]{}#&*!|>'"%@`]''');
final _yamlPlainForbiddenAnywhere = RegExp(r'''[:#\[\]{},&*!|>'"%@`]''');

bool _yamlNeedsQuoting(String value) {
  if (value.isEmpty) return true;
  if (value != value.trim()) return true;
  if (_yamlPlainForbiddenStart.hasMatch(value)) return true;
  if (_yamlPlainForbiddenAnywhere.hasMatch(value)) return true;
  if (value.contains('\n') || value.contains('\r')) return true;
  if (value.contains('---') || value.contains('...')) return true;
  final lower = value.toLowerCase();
  if (const {
    'null',
    '~',
    'true',
    'false',
    'yes',
    'no',
    'on',
    'off',
    '.nan',
    '.inf',
    '-.inf',
    '+.inf',
  }.contains(lower)) {
    return true;
  }
  if (int.tryParse(value) != null) return true;
  if (double.tryParse(value) != null) return true;
  if (RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(value)) return true;
  return false;
}

String _yamlScalar(String value, {bool isKey = false}) {
  if (!_yamlNeedsQuoting(value)) return value;
  final escaped = value
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r')
      .replaceAll('\t', r'\t');
  return '"$escaped"';
}

/// Converts a JSON document to TOML.
///
/// The top-level JSON value must be an object, since a TOML document is a
/// table of key/value pairs. Values TOML cannot represent (such as `null`)
/// are rejected.
///
/// Throws a [FormatException] when [input] is not valid JSON or cannot be
/// represented as TOML.
String jsonToToml(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('Paste JSON to convert.');
  }
  final Object? value;
  try {
    value = jsonDecode(trimmed);
  } on FormatException catch (error) {
    throw FormatException('Invalid JSON: ${error.message}');
  }
  if (value is! Map) {
    throw const FormatException(
      'Only a JSON object can be converted to TOML; '
      'wrap the value in an object first.',
    );
  }
  final prepared = _prepareForToml(value) as Map;
  try {
    return TomlDocument.fromMap(prepared).toString();
  } on TomlException catch (error) {
    throw FormatException('Cannot convert to TOML: ${error.message}');
  }
}

/// Converts a TOML document to pretty-printed JSON.
///
/// Throws a [FormatException] when [input] is not valid TOML, or when it
/// contains values JSON cannot represent (such as `inf` or `nan`).
String tomlToJson(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    throw const FormatException('Paste TOML to convert.');
  }
  final Map<String, dynamic> parsed;
  try {
    parsed = TomlDocument.parse(trimmed).toMap();
  } on TomlException catch (error) {
    throw FormatException('Invalid TOML: ${error.message}');
  }
  final normalized = _normalizeForJson(_normalizeTomlValues(parsed));
  return const JsonEncoder.withIndent('  ').convert(normalized);
}

/// Replaces values TOML cannot represent (`null`) with a clear error and
/// wraps whole-number doubles so they stay floats in TOML.
Object? _prepareForToml(Object? value) {
  return switch (value) {
    Map() => <String, Object?>{
      for (final entry in value.entries)
        entry.key.toString(): _prepareForToml(entry.value),
    },
    List() => [for (final item in value) _prepareForToml(item)],
    null => throw const FormatException(
      'TOML has no null value; remove nulls before converting.',
    ),
    double() => TomlFloat(value),
    _ => value,
  };
}

/// Converts TOML date/time values to ISO 8601 strings and rejects values
/// JSON cannot represent (`inf`, `nan`).
Object? _normalizeTomlValues(Object? value) {
  return switch (value) {
    Map() => <String, Object?>{
      for (final entry in value.entries)
        entry.key.toString(): _normalizeTomlValues(entry.value),
    },
    List() => [for (final item in value) _normalizeTomlValues(item)],
    TomlOffsetDateTime() => value.toUtcDateTime().toIso8601String(),
    TomlLocalDateTime() => _tomlLocalDateTime(value),
    TomlLocalDate() => value.toString(),
    TomlLocalTime() => value.toString(),
    double() when value.isNaN || value.isInfinite => throw FormatException(
      'TOML value ${value > 0
          ? 'inf'
          : value < 0
          ? '-inf'
          : 'nan'} '
      'cannot be represented in JSON.',
    ),
    _ => value,
  };
}

String _tomlLocalDateTime(TomlLocalDateTime value) {
  final date = value.date;
  final time = value.time;
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-${day}T$time';
}

String _decodeFragment(String fragment) {
  try {
    return Uri.decodeComponent(fragment);
  } on ArgumentError {
    return fragment;
  } on FormatException {
    return fragment;
  }
}

DateTime dateTimeFromEpoch(String value, EpochUnit unit) {
  final timestamp = int.tryParse(value.trim());
  if (timestamp == null) {
    throw const FormatException('Enter a whole-number Unix timestamp.');
  }

  final isMilliseconds = switch (unit) {
    EpochUnit.automatic => timestamp.abs() >= 100000000000,
    EpochUnit.seconds => false,
    EpochUnit.milliseconds => true,
  };
  final milliseconds = isMilliseconds ? timestamp : timestamp * 1000;
  if (milliseconds.abs() > 8640000000000000) {
    throw const FormatException(
      'Timestamp is outside the supported date range.',
    );
  }
  return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
}

DateTime dateTimeFromInput(String value) {
  final input = value.trim();
  if (input.isEmpty) {
    throw const FormatException('Enter a date and time to convert.');
  }
  return DateTime.parse(input);
}

int calendarDaysBetween(String start, String end) {
  DateTime parseDate(String value) {
    final input = value.trim();
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(input);
    if (match == null) {
      throw const FormatException('Enter dates in YYYY-MM-DD format.');
    }
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw const FormatException('Enter a valid calendar date.');
    }
    return date;
  }

  return parseDate(end).difference(parseDate(start)).inDays;
}

int secondsBetweenTimes(String start, String end) {
  int parseTime(String value) {
    final match = RegExp(
      r'^([01]\d|2[0-3]):([0-5]\d):([0-5]\d)$',
    ).firstMatch(value.trim());
    if (match == null) {
      throw const FormatException('Enter times in HH:mm:ss format.');
    }

    return int.parse(match[1]!) * 3600 +
        int.parse(match[2]!) * 60 +
        int.parse(match[3]!);
  }

  return parseTime(end) - parseTime(start);
}

double percentChange(double number1, double number2) {
  if (!number1.isFinite || !number2.isFinite) {
    throw const FormatException('Enter finite numbers.');
  }
  if (number1 == 0) {
    throw const FormatException('Number 1 must not be zero.');
  }
  final change = ((number2 - number1) / number1) * 100;
  if (!change.isFinite) {
    throw const FormatException(
      'The percent change is outside the supported range.',
    );
  }
  return change;
}

String sha1Hex(String value) {
  return crypto.sha1
      .convert(utf8.encode(value))
      .bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
}

String sha256Hex(String value) {
  return crypto.sha256
      .convert(utf8.encode(value))
      .bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
}

String hmacSha256Hex(String value, String key) {
  final hmac = crypto.Hmac(crypto.sha256, utf8.encode(key));
  return hmac
      .convert(utf8.encode(value))
      .bytes
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
}

List<int> parseCryptoKey(
  String value,
  CryptoKeyFormat format,
  int expectedLength,
  String fieldName,
) {
  if (value.isEmpty) {
    throw FormatException('Enter $fieldName.');
  }
  final bytes = format == CryptoKeyFormat.hex
      ? parseHexBytes(value, fieldName)
      : utf8.encode(value);
  if (bytes.length != expectedLength) {
    throw FormatException(
      '$fieldName must contain exactly $expectedLength bytes.',
    );
  }
  return bytes;
}

List<int> parseAesIv(String value, CryptoKeyFormat format) {
  if (value.isEmpty) {
    throw const FormatException('Enter IV.');
  }
  final bytes = format == CryptoKeyFormat.hex
      ? parseHexBytes(value, 'IV')
      : utf8.encode(value);
  if (bytes.length != 16) {
    throw const FormatException('IV must contain exactly 16 bytes.');
  }
  return bytes;
}

List<int> parseHexBytes(String value, String fieldName) {
  final normalized = value.trim();
  if (normalized.length.isOdd ||
      !RegExp(r'^[0-9a-fA-F]*$').hasMatch(normalized)) {
    throw FormatException('$fieldName must be valid hexadecimal.');
  }
  return List<int>.generate(
    normalized.length ~/ 2,
    (index) =>
        int.parse(normalized.substring(index * 2, index * 2 + 2), radix: 16),
  );
}

Future<String> encryptAesCbc({
  required String plaintext,
  required String key,
  required String iv,
  required CryptoKeyFormat keyFormat,
  required CryptoKeyFormat ivFormat,
  required AesKeyLength keyLength,
}) async {
  final keyBytes = parseCryptoKey(key, keyFormat, switch (keyLength) {
    AesKeyLength.bits128 => 16,
    AesKeyLength.bits192 => 24,
    AesKeyLength.bits256 => 32,
  }, 'Key');
  final ivBytes = parseAesIv(iv, ivFormat);
  final algorithm = _aesCbc(keyLength);
  final secretBox = await algorithm.encrypt(
    utf8.encode(plaintext),
    secretKey: SecretKey(keyBytes),
    nonce: ivBytes,
  );
  return secretBox.cipherText
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
}

Future<String> decryptAesCbc({
  required String ciphertextHex,
  required String key,
  required String iv,
  required CryptoKeyFormat keyFormat,
  required CryptoKeyFormat ivFormat,
  required AesKeyLength keyLength,
}) async {
  final keyBytes = parseCryptoKey(key, keyFormat, switch (keyLength) {
    AesKeyLength.bits128 => 16,
    AesKeyLength.bits192 => 24,
    AesKeyLength.bits256 => 32,
  }, 'Key');
  final ivBytes = parseAesIv(iv, ivFormat);
  final cipherText = parseHexBytes(ciphertextHex, 'Ciphertext');
  if (cipherText.isEmpty || cipherText.length % 16 != 0) {
    throw const FormatException(
      'Ciphertext must be non-empty hexadecimal with a 16-byte block length.',
    );
  }
  final algorithm = _aesCbc(keyLength);
  final bytes = await algorithm.decrypt(
    SecretBox(cipherText, nonce: ivBytes, mac: Mac.empty),
    secretKey: SecretKey(keyBytes),
  );
  return utf8.decode(bytes, allowMalformed: false);
}

AesCbc _aesCbc(AesKeyLength keyLength) {
  return switch (keyLength) {
    AesKeyLength.bits128 => AesCbc.with128bits(
      macAlgorithm: MacAlgorithm.empty,
    ),
    AesKeyLength.bits192 => AesCbc.with192bits(
      macAlgorithm: MacAlgorithm.empty,
    ),
    AesKeyLength.bits256 => AesCbc.with256bits(
      macAlgorithm: MacAlgorithm.empty,
    ),
  };
}
