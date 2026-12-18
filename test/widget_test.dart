import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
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

  group('URL parameter parser', () {
    test('parses a full URL into parts and decoded parameters', () {
      final parsed = parseUrlParameters(
        'https://example.com:8443/search?q=hello+world&tag=a&tag=b&empty=&flag#results',
      );

      expect(parsed.isFullUrl, isTrue);
      expect(parsed.base, 'https://example.com:8443/search');
      expect(parsed.scheme, 'https');
      expect(parsed.host, 'example.com');
      expect(parsed.port, 8443);
      expect(parsed.path, '/search');
      expect(parsed.fragment, 'results');
      expect(
        parsed.parameters.map((p) => (p.name, p.value, p.hasValue)).toList(),
        [
          ('q', 'hello world', true),
          ('tag', 'a', true),
          ('tag', 'b', true),
          ('empty', '', true),
          ('flag', '', false),
        ],
      );
      expect(parsed.queryString, 'q=hello+world&tag=a&tag=b&empty=&flag');
    });

    test('parses bare query strings with or without a leading ?', () {
      final withQuestionMark = parseUrlParameters('?a=1&b=two%20words');
      final withoutQuestionMark = parseUrlParameters('a=1&b=two%20words');

      for (final parsed in [withQuestionMark, withoutQuestionMark]) {
        expect(parsed.isFullUrl, isFalse);
        expect(parsed.base, '');
        expect(parsed.parameters.map((p) => (p.name, p.value)).toList(), [
          ('a', '1'),
          ('b', 'two words'),
        ]);
      }
    });

    test('parses a path with a query string', () {
      final parsed = parseUrlParameters('/api/items?page=2#top');

      expect(parsed.isFullUrl, isFalse);
      expect(parsed.base, '/api/items');
      expect(parsed.path, '/api/items');
      expect(parsed.fragment, 'top');
      expect(parsed.parameters.single.value, '2');
    });

    test('groups repeated parameters into JSON arrays', () {
      final parsed = parseUrlParameters('tag=a&tag=b&single=1');

      expect(
        urlParametersToJson(parsed.parameters),
        '{\n  "tag": [\n    "a",\n    "b"\n  ],\n  "single": "1"\n}',
      );
    });

    test('rejects empty input and invalid percent-encoding', () {
      expect(() => parseUrlParameters('  '), throwsFormatException);
      expect(() => parseUrlParameters('q=%zz'), throwsFormatException);
    });
  });

  group('JSON/YAML converters', () {
    test('converts JSON to YAML', () {
      expect(
        jsonToYaml(
          '{"name":"little tools","count":3,"enabled":true,'
          '"tags":["a","b"],"nested":{"x":1},"empty":null}',
        ),
        'name: little tools\n'
        'count: 3\n'
        'enabled: true\n'
        'tags:\n'
        '  - a\n'
        '  - b\n'
        'nested:\n'
        '  x: 1\n'
        'empty: null\n',
      );
    });

    test('quotes strings that YAML would misread', () {
      expect(
        jsonToYaml('{"a":"true","b":"123","c":"a: b","d":""}'),
        'a: "true"\n'
        'b: "123"\n'
        'c: "a: b"\n'
        'd: ""\n',
      );
    });

    test('converts YAML to JSON', () {
      expect(
        yamlToJson(
          'name: little tools\n'
          'count: 3\n'
          'enabled: true\n'
          'tags:\n'
          '  - a\n'
          '  - b\n'
          'nested:\n'
          '  x: 1\n'
          'empty: null\n',
        ),
        '{\n'
        '  "name": "little tools",\n'
        '  "count": 3,\n'
        '  "enabled": true,\n'
        '  "tags": [\n'
        '    "a",\n'
        '    "b"\n'
        '  ],\n'
        '  "nested": {\n'
        '    "x": 1\n'
        '  },\n'
        '  "empty": null\n'
        '}',
      );
    });

    test('round-trips JSON through YAML and back', () {
      const json =
          '{"users":[{"name":"Ada","roles":["admin","dev"]}],"total":1.5}';
      expect(yamlToJson(jsonToYaml(json)), contains('"total": 1.5'));
      expect(yamlToJson(jsonToYaml(json)), contains('"name": "Ada"'));
    });

    test('rejects invalid JSON and YAML', () {
      expect(() => jsonToYaml('{not json'), throwsFormatException);
      expect(() => jsonToYaml('  '), throwsFormatException);
      expect(() => yamlToJson('a: [1, 2'), throwsFormatException);
      expect(() => yamlToJson('  '), throwsFormatException);
    });
  });

  group('JSON/TOML converters', () {
    test('converts JSON to TOML', () {
      expect(
        jsonToToml(
          '{"name":"little tools","count":3,"enabled":true,'
          '"ratio":1.5,"tags":["a","b"],"nested":{"x":1}}',
        ),
        "name = 'little tools'\n"
        'count = 3\n'
        'enabled = true\n'
        'ratio = 1.5\n'
        "tags = ['a', 'b']\n"
        '\n'
        '[nested]\n'
        'x = 1\n',
      );
    });

    test('keeps whole-number floats as floats in TOML', () {
      expect(jsonToToml('{"whole":2.0}'), 'whole = 2.0\n');
    });

    test('converts TOML to JSON', () {
      expect(
        tomlToJson(
          'name = "little tools"\n'
          'count = 3\n'
          'enabled = true\n'
          'ratio = 1.5\n'
          'tags = ["a", "b"]\n'
          '\n'
          '[nested]\n'
          'x = 1\n'
          '\n'
          '[[users]]\n'
          'name = "Ada"\n'
          'roles = ["admin", "dev"]\n',
        ),
        '{\n'
        '  "name": "little tools",\n'
        '  "count": 3,\n'
        '  "enabled": true,\n'
        '  "ratio": 1.5,\n'
        '  "tags": [\n'
        '    "a",\n'
        '    "b"\n'
        '  ],\n'
        '  "nested": {\n'
        '    "x": 1\n'
        '  },\n'
        '  "users": [\n'
        '    {\n'
        '      "name": "Ada",\n'
        '      "roles": [\n'
        '        "admin",\n'
        '        "dev"\n'
        '      ]\n'
        '    }\n'
        '  ]\n'
        '}',
      );
    });

    test('converts TOML date-times to ISO 8601 strings', () {
      expect(
        tomlToJson(
          'a = 1979-05-27T07:32:00Z\n'
          'b = 1979-05-27 07:32:00\n'
          'c = 1979-05-27\n'
          'd = 07:32:00\n',
        ),
        '{\n'
        '  "a": "1979-05-27T07:32:00.000Z",\n'
        '  "b": "1979-05-27T07:32",\n'
        '  "c": "1979-05-27",\n'
        '  "d": "07:32"\n'
        '}',
      );
    });

    test('round-trips JSON through TOML and back', () {
      const json =
          '{"users":[{"name":"Ada","roles":["admin","dev"]}],"total":1.5}';
      expect(tomlToJson(jsonToToml(json)), contains('"total": 1.5'));
      expect(tomlToJson(jsonToToml(json)), contains('"name": "Ada"'));
    });

    test('rejects invalid JSON and TOML', () {
      expect(() => jsonToToml('{not json'), throwsFormatException);
      expect(() => jsonToToml('  '), throwsFormatException);
      expect(() => jsonToToml('[1,2,3]'), throwsFormatException);
      expect(() => jsonToToml('{"a":null}'), throwsFormatException);
      expect(() => tomlToJson('a = [1, 2'), throwsFormatException);
      expect(() => tomlToJson('  '), throwsFormatException);
      expect(() => tomlToJson('a = inf'), throwsFormatException);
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

    test('calculates signed calendar-day differences', () {
      expect(calendarDaysBetween('2024-02-28', '2024-03-01'), 2);
      expect(calendarDaysBetween('2024-03-01', '2024-02-28'), -2);
      expect(
        () => calendarDaysBetween('2024-02-30', '2024-03-01'),
        throwsFormatException,
      );
    });

    test('calculates signed seconds between times', () {
      expect(secondsBetweenTimes('09:00:00', '17:30:00'), 30600);
      expect(secondsBetweenTimes('00:00:10', '00:00:00'), -10);
      expect(
        () => secondsBetweenTimes('24:00:00', '00:00:00'),
        throwsFormatException,
      );
    });
  });

  group('percent change', () {
    test('calculates positive and negative changes', () {
      expect(percentChange(80, 100), 25);
      expect(percentChange(100, 80), -20);
    });

    test('rejects a zero starting value and non-finite numbers', () {
      expect(() => percentChange(0, 100), throwsFormatException);
      expect(() => percentChange(double.infinity, 100), throwsFormatException);
      expect(() => percentChange(-1e308, 1e308), throwsFormatException);
    });
  });

  group('crypto converters', () {
    test('hashes text with SHA-1 and SHA-256', () {
      expect(sha1Hex('abc'), 'a9993e364706816aba3e25717850c26c9cd0d89d');
      expect(
        sha256Hex('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('calculates HMAC-SHA256', () {
      expect(
        hmacSha256Hex('hello', 'secret'),
        '88aab3ede8d3adf94d26ab90d3bafd4a2083070c3bcce9c014ee04a443847c0b',
      );
    });

    test('AES-CBC round-trips text', () async {
      const key =
          '000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f';
      const iv = '000102030405060708090a0b0c0d0e0f';
      final encrypted = await encryptAesCbc(
        plaintext: 'Hello, AES!',
        key: key,
        iv: iv,
        keyFormat: CryptoKeyFormat.hex,
        ivFormat: CryptoKeyFormat.hex,
        keyLength: AesKeyLength.bits256,
      );
      expect(
        await decryptAesCbc(
          ciphertextHex: encrypted,
          key: key,
          iv: iv,
          keyFormat: CryptoKeyFormat.hex,
          ivFormat: CryptoKeyFormat.hex,
          keyLength: AesKeyLength.bits256,
        ),
        'Hello, AES!',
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

  testWidgets('opens the left utility menu on small screens', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UtilityHubApp());

    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('URL encoder'), findsOneWidget);
    await tester.tap(find.text('URL encoder').last);
    await tester.pumpAndSettle();

    expect(find.text('Plain text'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('parses URL parameters from entered text', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UtilityHubApp());
    await tester.tap(find.text('URL parameter parser').first);
    await tester.pumpAndSettle();

    expect(find.text('URL or query string'), findsOneWidget);
    expect(find.text('Parsed parameters will appear here...'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('url-params-input')),
      'https://example.com/search?q=hello+world&page=2',
    );
    await tester.pump();

    expect(find.text('Query parameters (2)'), findsOneWidget);
    expect(find.text('hello world'), findsOneWidget);
    expect(find.text('example.com'), findsOneWidget);
  });

  testWidgets('converts JSON to YAML from entered text', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UtilityHubApp());
    await tester.tap(find.text('JSON ↔ YAML converter').first);
    await tester.pumpAndSettle();

    expect(find.text('JSON input'), findsOneWidget);
    expect(find.text('YAML result'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('json-yaml-input')),
      '{"name":"little tools","count":3}',
    );
    await tester.pump();

    expect(find.textContaining('name: little tools'), findsOneWidget);
    expect(find.textContaining('count: 3'), findsOneWidget);
  });

  testWidgets('converts JSON to TOML from entered text', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UtilityHubApp());
    await tester.tap(find.text('JSON ↔ TOML converter').first);
    await tester.pumpAndSettle();

    expect(find.text('JSON input'), findsOneWidget);
    expect(find.text('TOML result'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('json-toml-input')),
      '{"name":"little tools","count":3}',
    );
    await tester.pump();

    expect(find.textContaining("name = 'little tools'"), findsOneWidget);
    expect(find.textContaining('count = 3'), findsOneWidget);
  });

  testWidgets('generates a QR code from entered text', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UtilityHubApp());
    await tester.tap(find.text('QR code generator').first);
    await tester.pumpAndSettle();

    expect(find.text('Text or URL'), findsOneWidget);
    expect(find.byKey(const ValueKey('qr-preview')), findsNothing);
    expect(find.text('Download PNG'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('qr-input')),
      'https://example.com/hello',
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('qr-preview')), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('25 characters'), findsOneWidget);
  });

  testWidgets('calculates date and time differences', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UtilityHubApp());
    await tester.tap(find.text('Unix time').first);
    await tester.pumpAndSettle();

    expect(find.text('30 days'), findsOneWidget);

    await tester.tap(find.text('Time difference'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('start-time-input')),
      '09:00:00',
    );
    await tester.enterText(
      find.byKey(const ValueKey('end-time-input')),
      '17:30:00',
    );
    await tester.pump();

    expect(find.text('30600 seconds'), findsOneWidget);
  });

  testWidgets('calculates percent change from entered numbers', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const UtilityHubApp());
    await tester.tap(find.text('Percent change').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('percent-change-number1')),
      '80',
    );
    await tester.enterText(
      find.byKey(const ValueKey('percent-change-number2')),
      '100',
    );
    await tester.pump();

    expect(find.text('25.00%'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('percent-change-number1')),
      '0',
    );
    await tester.pump();

    expect(find.text('Number 1 must not be zero.'), findsOneWidget);
    expect(find.text('25.00%'), findsNothing);
  });
}
