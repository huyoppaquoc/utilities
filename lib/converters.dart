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
