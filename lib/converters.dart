import 'dart:convert';
import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

enum TextUtilityKind { base64, url }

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
