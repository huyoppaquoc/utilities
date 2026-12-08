import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'converters.dart';

const _ink = Color(0xFF202A35);
const _muted = Color(0xFF76818D);
const _line = Color(0xFFE7EBEF);
const _canvas = Color(0xFFF6F8F9);
const _green = Color(0xFF277A63);
const _greenPale = Color(0xFFEAF4F0);

void main() {
  runApp(const UtilityHubApp());
}

class UtilityHubApp extends StatelessWidget {
  const UtilityHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Little Tools',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _green,
          primary: _green,
          surface: Colors.white,
          error: const Color(0xFFB54747),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            color: _ink,
            fontSize: 34,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.3,
          ),
          titleLarge: TextStyle(
            color: _ink,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          bodyMedium: TextStyle(color: _ink, fontSize: 14, height: 1.5),
          bodySmall: TextStyle(color: _muted, fontSize: 12, height: 1.5),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _green, width: 1.5),
          ),
          hintStyle: const TextStyle(color: Color(0xFFA3ACB4), fontSize: 13),
        ),
      ),
      home: const UtilityHomePage(),
    );
  }
}

enum _Utility { base64, url, time }

extension on _Utility {
  String get title => switch (this) {
    _Utility.base64 => 'Base64 encoder',
    _Utility.url => 'URL encoder',
    _Utility.time => 'Unix time',
  };

  String get description => switch (this) {
    _Utility.base64 => 'Encode or decode text with Base64.',
    _Utility.url => 'Make text safe to use in a URL.',
    _Utility.time => 'Convert between dates and Unix timestamps.',
  };

  IconData get icon => switch (this) {
    _Utility.base64 => Icons.data_object_rounded,
    _Utility.url => Icons.link_rounded,
    _Utility.time => Icons.schedule_rounded,
  };

  String get category => switch (this) {
    _Utility.base64 || _Utility.url => 'TEXT',
    _Utility.time => 'TIME',
  };
}

class UtilityHomePage extends StatefulWidget {
  const UtilityHomePage({super.key});

  @override
  State<UtilityHomePage> createState() => _UtilityHomePageState();
}

class _UtilityHomePageState extends State<UtilityHomePage> {
  _Utility _selected = _Utility.base64;

  void _select(_Utility utility) {
    setState(() => _selected = utility);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 20 : 40,
                    vertical: compact ? 22 : 34,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _TopBar(),
                      const SizedBox(height: 52),
                      Text(
                        'The little things, handled.',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontSize: compact ? 29 : 36),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'A few handy tools for the everyday bits of building.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _muted,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 34),
                      if (compact) ...[
                        _MobileNavigation(
                          selected: _selected,
                          onSelect: _select,
                        ),
                        const SizedBox(height: 18),
                        _Workspace(utility: _selected),
                      ] else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 244,
                              child: _DesktopNavigation(
                                selected: _selected,
                                onSelect: _select,
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(child: _Workspace(utility: _selected)),
                          ],
                        ),
                      const SizedBox(height: 28),
                      const _Footer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _green,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 23),
        ),
        const SizedBox(width: 11),
        Text(
          'little tools',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: _line),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline_rounded, color: _green, size: 15),
              SizedBox(width: 7),
              Text(
                'Everything stays on your device',
                style: TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DesktopNavigation extends StatelessWidget {
  const _DesktopNavigation({required this.selected, required this.onSelect});

  final _Utility selected;
  final ValueChanged<_Utility> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 12, bottom: 11),
          child: Text(
            'YOUR TOOLBOX',
            style: TextStyle(
              color: _muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
        ),
        for (final utility in _Utility.values) ...[
          _NavigationTile(
            utility: utility,
            selected: selected == utility,
            onTap: () => onSelect(utility),
          ),
          if (utility == _Utility.url)
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Divider(height: 1, color: _line),
            ),
        ],
      ],
    );
  }
}

class _NavigationTile extends StatelessWidget {
  const _NavigationTile({
    required this.utility,
    required this.selected,
    required this.onTap,
  });

  final _Utility utility;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: selected ? _line : Colors.transparent),
            ),
            child: Row(
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: selected ? _greenPale : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    utility.icon,
                    size: 18,
                    color: selected ? _green : _muted,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        utility.title,
                        style: TextStyle(
                          color: _ink,
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        utility.category,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 9,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.chevron_right_rounded, color: _green),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNavigation extends StatelessWidget {
  const _MobileNavigation({required this.selected, required this.onSelect});

  final _Utility selected;
  final ValueChanged<_Utility> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final utility in _Utility.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(
                  utility.icon,
                  size: 16,
                  color: selected == utility ? _green : _muted,
                ),
                label: Text(utility.title),
                selected: selected == utility,
                onSelected: (_) => onSelect(utility),
                showCheckmark: false,
                backgroundColor: Colors.white,
                selectedColor: _greenPale,
                side: BorderSide(color: selected == utility ? _green : _line),
                labelStyle: TextStyle(
                  color: selected == utility ? _green : _ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Workspace extends StatelessWidget {
  const _Workspace({required this.utility});

  final _Utility utility;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080E2433),
            blurRadius: 22,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _greenPale,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(utility.icon, color: _green, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        utility.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        utility.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(height: 1, color: _line),
            const SizedBox(height: 22),
            switch (utility) {
              _Utility.base64 => const _TextUtilityPanel(
                kind: TextUtilityKind.base64,
              ),
              _Utility.url => const _TextUtilityPanel(
                kind: TextUtilityKind.url,
              ),
              _Utility.time => const _TimeUtilityPanel(),
            },
          ],
        ),
      ),
    );
  }
}

class _TextUtilityPanel extends StatefulWidget {
  const _TextUtilityPanel({required this.kind});

  final TextUtilityKind kind;

  @override
  State<_TextUtilityPanel> createState() => _TextUtilityPanelState();
}

class _TextUtilityPanelState extends State<_TextUtilityPanel> {
  final _inputController = TextEditingController();
  bool _isEncode = true;
  String _result = '';
  String? _error;

  String get _inputLabel => _isEncode ? 'Plain text' : 'Encoded text';
  String get _outputLabel => _isEncode ? 'Encoded result' : 'Decoded result';

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    final input = _inputController.text;
    if (input.isEmpty) {
      setState(() {
        _result = '';
        _error = null;
      });
      return;
    }

    try {
      final result = _isEncode
          ? encodeUtilityText(widget.kind, input)
          : decodeUtilityText(widget.kind, input);
      setState(() {
        _result = result;
        _error = null;
      });
    } on FormatException catch (error) {
      setState(() {
        _result = '';
        _error = error.message.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('Encode')),
            ButtonSegment(value: false, label: Text('Decode')),
          ],
          selected: {_isEncode},
          onSelectionChanged: (selection) {
            setState(() => _isEncode = selection.first);
            _convert();
          },
          showSelectedIcon: false,
        ),
        const SizedBox(height: 21),
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 570;
            final input = _TextInputPane(
              label: _inputLabel,
              controller: _inputController,
              hint: _isEncode
                  ? 'Type or paste your text here...'
                  : widget.kind == TextUtilityKind.base64
                  ? 'Paste Base64 text here...'
                  : 'Paste URL-encoded text here...',
              onChanged: (_) => _convert(),
              error: _error,
              key: const ValueKey('utility-input'),
            );
            final output = _TextOutputPane(
              label: _outputLabel,
              value: _result,
              onCopy: _result.isEmpty
                  ? null
                  : () => _copyText(context, _result),
            );
            if (stacked) {
              return Column(
                children: [input, const SizedBox(height: 17), output],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: input),
                const SizedBox(width: 16),
                Expanded(child: output),
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            const Icon(Icons.bolt_rounded, size: 15, color: _green),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                widget.kind == TextUtilityKind.base64
                    ? 'Unicode-friendly · works entirely in your browser'
                    : 'Encodes URL components · works entirely in your browser',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                _inputController.clear();
                _convert();
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Clear'),
              style: TextButton.styleFrom(
                foregroundColor: _muted,
                textStyle: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TextInputPane extends StatelessWidget {
  const _TextInputPane({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.error,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 9),
        TextField(
          key: key,
          controller: controller,
          onChanged: onChanged,
          minLines: 6,
          maxLines: 6,
          style: const TextStyle(
            color: _ink,
            fontSize: 13,
            height: 1.5,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(hintText: hint, alignLabelWithHint: true),
        ),
        if (error != null) ...[
          const SizedBox(height: 7),
          Text(
            error!,
            style: const TextStyle(color: Color(0xFFB54747), fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _TextOutputPane extends StatelessWidget {
  const _TextOutputPane({
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _FieldLabel(label)),
            IconButton(
              tooltip: 'Copy result',
              onPressed: onCopy,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.content_copy_rounded, size: 16),
              color: _muted,
            ),
          ],
        ),
        const SizedBox(height: 1),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 164),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAF9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _line),
          ),
          child: value.isEmpty
              ? const Text(
                  'Your result will appear here...',
                  style: TextStyle(color: Color(0xFFA3ACB4), fontSize: 13),
                )
              : SelectableText(
                  value,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    height: 1.5,
                    fontFamily: 'monospace',
                  ),
                ),
        ),
      ],
    );
  }
}

enum _TimeDirection { timestampToDate, dateToTimestamp }

class _TimeUtilityPanel extends StatefulWidget {
  const _TimeUtilityPanel();

  @override
  State<_TimeUtilityPanel> createState() => _TimeUtilityPanelState();
}

class _TimeUtilityPanelState extends State<_TimeUtilityPanel> {
  late final TextEditingController _inputController;
  _TimeDirection _direction = _TimeDirection.timestampToDate;
  EpochUnit _unit = EpochUnit.automatic;
  List<(String, String)> _results = [];
  String? _error;

  bool get _timestampToDate => _direction == _TimeDirection.timestampToDate;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController(
      text: (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString(),
    );
    _convert();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _results = [];
        _error = null;
      });
      return;
    }

    try {
      final date = _timestampToDate
          ? dateTimeFromEpoch(input, _unit)
          : dateTimeFromInput(input);
      final local = date.toLocal();
      final results = _timestampToDate
          ? <(String, String)>[
              ('Local time', _formatDateTime(local, includeOffset: true)),
              ('UTC', date.toUtc().toIso8601String()),
            ]
          : <(String, String)>[
              ('Unix timestamp (seconds)', _secondsString(date)),
              (
                'Unix timestamp (milliseconds)',
                '${date.millisecondsSinceEpoch}',
              ),
            ];
      setState(() {
        _results = results;
        _error = null;
      });
    } on FormatException catch (error) {
      setState(() {
        _results = [];
        _error = error.message.toString();
      });
    } on RangeError {
      setState(() {
        _results = [];
        _error = 'That date is outside the supported range.';
      });
    }
  }

  void _setDirection(_TimeDirection direction) {
    if (_direction == direction) return;
    _direction = direction;
    _inputController.text = direction == _TimeDirection.timestampToDate
        ? (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString()
        : DateTime.now().toIso8601String();
    _convert();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<_TimeDirection>(
          segments: const [
            ButtonSegment(
              value: _TimeDirection.timestampToDate,
              label: Text('Timestamp → date'),
            ),
            ButtonSegment(
              value: _TimeDirection.dateToTimestamp,
              label: Text('Date → timestamp'),
            ),
          ],
          selected: {_direction},
          onSelectionChanged: (selection) => _setDirection(selection.first),
          showSelectedIcon: false,
        ),
        const SizedBox(height: 21),
        Row(
          children: [
            Expanded(
              child: _FieldLabel(
                _timestampToDate ? 'Unix timestamp' : 'Date and time',
              ),
            ),
            if (_timestampToDate)
              DropdownButton<EpochUnit>(
                value: _unit,
                underline: const SizedBox.shrink(),
                borderRadius: BorderRadius.circular(12),
                style: const TextStyle(
                  color: _ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                items: const [
                  DropdownMenuItem(
                    value: EpochUnit.automatic,
                    child: Text('Auto-detect'),
                  ),
                  DropdownMenuItem(
                    value: EpochUnit.seconds,
                    child: Text('Seconds'),
                  ),
                  DropdownMenuItem(
                    value: EpochUnit.milliseconds,
                    child: Text('Milliseconds'),
                  ),
                ],
                onChanged: (unit) {
                  if (unit == null) return;
                  setState(() => _unit = unit);
                  _convert();
                },
              ),
          ],
        ),
        const SizedBox(height: 9),
        TextField(
          key: const ValueKey('time-input'),
          controller: _inputController,
          onChanged: (_) => _convert(),
          keyboardType: _timestampToDate
              ? TextInputType.number
              : TextInputType.datetime,
          style: const TextStyle(
            color: _ink,
            fontSize: 13,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(
            hintText: _timestampToDate
                ? 'e.g. 1700000000'
                : 'e.g. 2024-01-31T14:30:00',
            suffixIcon: IconButton(
              tooltip: 'Use current time',
              onPressed: () {
                _inputController.text = _timestampToDate
                    ? (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString()
                    : DateTime.now().toIso8601String();
                _convert();
              },
              icon: const Icon(Icons.schedule_rounded, size: 19),
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: const TextStyle(color: Color(0xFFB54747), fontSize: 12),
          ),
        ],
        const SizedBox(height: 23),
        _FieldLabel(_timestampToDate ? 'Date and time' : 'Unix timestamps'),
        const SizedBox(height: 10),
        if (_results.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAF9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _line),
            ),
            child: const Text(
              'Converted values will appear here...',
              style: TextStyle(color: Color(0xFFA3ACB4), fontSize: 13),
            ),
          )
        else
          for (final (label, value) in _results)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _TimeResult(
                label: label,
                value: value,
                onCopy: () => _copyText(context, value),
              ),
            ),
        const SizedBox(height: 7),
        const Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 15, color: _green),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'Dates without a timezone use your local time. Conversion stays in your browser.',
                style: TextStyle(color: _muted, fontSize: 11, height: 1.5),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TimeResult extends StatelessWidget {
  const _TimeResult({
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 11, 8, 11),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy $label',
            onPressed: onCopy,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.content_copy_rounded, size: 16),
            color: _muted,
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: _ink,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.shield_outlined, size: 14, color: _muted),
        SizedBox(width: 7),
        Text(
          'Private by design. Your data never leaves this page.',
          style: TextStyle(color: _muted, fontSize: 11),
        ),
      ],
    );
  }
}

String _secondsString(DateTime date) {
  return (date.millisecondsSinceEpoch / 1000).toStringAsFixed(3);
}

String _formatDateTime(DateTime date, {required bool includeOffset}) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  String threeDigits(int value) => value.toString().padLeft(3, '0');

  final datePart =
      '${date.year.toString().padLeft(4, '0')}-${twoDigits(date.month)}-${twoDigits(date.day)}';
  final timePart =
      '${twoDigits(date.hour)}:${twoDigits(date.minute)}:${twoDigits(date.second)}.${threeDigits(date.millisecond)}';
  if (!includeOffset) return '$datePart $timePart';

  final offset = date.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final absoluteOffset = offset.abs();
  return '$datePart $timePart UTC$sign${twoDigits(absoluteOffset.inHours)}:${twoDigits(absoluteOffset.inMinutes % 60)}';
}

Future<void> _copyText(BuildContext context, String value) async {
  await Clipboard.setData(ClipboardData(text: value));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Copied to clipboard'),
      behavior: SnackBarBehavior.floating,
      duration: Duration(seconds: 2),
    ),
  );
}
