import 'package:flutter/material.dart';

enum Utility {
  base64,
  url,
  urlParams,
  qrCode,
  jsonYaml,
  jsonToml,
  time,
  percentChange,
  aes,
  hashes,
  hmac,
}

extension UtilityDetails on Utility {
  String get title => switch (this) {
    Utility.base64 => 'Base64 encoder',
    Utility.url => 'URL encoder',
    Utility.urlParams => 'URL parameter parser',
    Utility.qrCode => 'QR code generator',
    Utility.jsonYaml => 'JSON ↔ YAML converter',
    Utility.jsonToml => 'JSON ↔ TOML converter',
    Utility.time => 'Unix time',
    Utility.percentChange => 'Percent change',
    Utility.aes => 'AES encrypt/decrypt',
    Utility.hashes => 'SHA / SHA-256',
    Utility.hmac => 'HMAC-SHA256',
  };

  String get description => switch (this) {
    Utility.base64 => 'Encode or decode text with Base64.',
    Utility.url => 'Make text safe to use in a URL.',
    Utility.urlParams => 'Split a URL into its query parameters.',
    Utility.qrCode => 'Turn text or a link into a QR code.',
    Utility.jsonYaml => 'Convert between JSON and YAML.',
    Utility.jsonToml => 'Convert between JSON and TOML.',
    Utility.time =>
      'Convert Unix timestamps and calculate date or time differences.',
    Utility.percentChange =>
      'Calculate the percentage change from one number to another.',
    Utility.aes => 'Encrypt or decrypt text with AES-CBC.',
    Utility.hashes => 'Generate SHA-1 or SHA-256 hashes.',
    Utility.hmac => 'Generate an HMAC-SHA256 signature.',
  };

  IconData get icon => switch (this) {
    Utility.base64 => Icons.data_object_rounded,
    Utility.url => Icons.link_rounded,
    Utility.urlParams => Icons.manage_search_rounded,
    Utility.qrCode => Icons.qr_code_2_rounded,
    Utility.jsonYaml => Icons.data_object_rounded,
    Utility.jsonToml => Icons.settings_rounded,
    Utility.time => Icons.schedule_rounded,
    Utility.percentChange => Icons.percent_rounded,
    Utility.aes => Icons.lock_outline_rounded,
    Utility.hashes => Icons.tag_rounded,
    Utility.hmac => Icons.key_rounded,
  };

  String get category => switch (this) {
    Utility.base64 ||
    Utility.url ||
    Utility.urlParams ||
    Utility.qrCode ||
    Utility.jsonYaml ||
    Utility.jsonToml => 'TEXT',
    Utility.time => 'TIME',
    Utility.percentChange => 'MATH',
    Utility.aes || Utility.hashes || Utility.hmac => 'CRYPTO',
  };
}
