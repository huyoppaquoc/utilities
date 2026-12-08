import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:utility_hub/converters.dart';
import 'package:utility_hub/main.dart';

void main() {
  group('text converters', () {
    test('Base64 round-trips Unicode text', () {
      const input = 'Hello 🌙';

      final encoded = encodeUtilityText(TextUtilityKind.base64, input);

      expect(encoded, 'SGVsbG8g8J+MmQ==');
      expect(decodeUtilityText(TextUtilityKind.base64, encoded), input);
    });

    test('URL components round-trip reserved characters', () {
      const input = 'hello world?q=a+b&x=/';

      final encoded = encodeUtilityText(TextUtilityKind.url, input);

      expect(encoded, 'hello%20world%3Fq%3Da%2Bb%26x%3D%2F');
      expect(decodeUtilityText(TextUtilityKind.url, encoded), input);
    });
  });

  group('time converters', () {
    test('auto-detects Unix seconds and milliseconds', () {
      expect(
        dateTimeFromEpoch('1700000000', EpochUnit.automatic),
        DateTime.utc(2023, 11, 14, 22, 13, 20),
      );
      expect(
        dateTimeFromEpoch('1700000000000', EpochUnit.automatic),
        DateTime.utc(2023, 11, 14, 22, 13, 20),
      );
    });

    test('parses ISO dates and reports invalid timestamps', () {
      expect(
        dateTimeFromInput('2024-01-31T14:30:00Z'),
        DateTime.utc(2024, 1, 31, 14, 30),
      );
      expect(
        () => dateTimeFromEpoch('not-a-timestamp', EpochUnit.seconds),
        throwsFormatException,
      );
    });
  });

  testWidgets('shows the utility workspace and switches tools', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UtilityHubApp());

    expect(find.text('The little things, handled.'), findsOneWidget);
    expect(find.text('Base64 encoder'), findsWidgets);

    await tester.tap(find.text('URL encoder').first);
    await tester.pumpAndSettle();

    expect(find.text('URL encoder'), findsWidgets);
    expect(find.text('Plain text'), findsOneWidget);
  });
}
