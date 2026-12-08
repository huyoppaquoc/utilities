import 'dart:convert';

enum TextUtilityKind { base64, url }

enum EpochUnit { automatic, seconds, milliseconds }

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
