import 'package:flutter/material.dart';

import '../../converters.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_chrome.dart';

class JsonTomlPanel extends StatefulWidget {
  const JsonTomlPanel({super.key});

  @override
  State<JsonTomlPanel> createState() => _JsonTomlPanelState();
}

class _JsonTomlPanelState extends State<JsonTomlPanel> {
  final _inputController = TextEditingController();
  JsonTomlDirection _direction = JsonTomlDirection.jsonToToml;
  String _result = '';
  String? _error;

  bool get _isJsonToToml => _direction == JsonTomlDirection.jsonToToml;

  String get _inputLabel => _isJsonToToml ? 'JSON input' : 'TOML input';
  String get _outputLabel => _isJsonToToml ? 'TOML result' : 'JSON result';
  String get _inputHint => _isJsonToToml
      ? 'Paste JSON here, e.g. {"name": "little tools", "count": 3}'
      : 'Paste TOML here, e.g.\nname = "little tools"\ncount = 3';

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _convert() {
    final input = _inputController.text;
    if (input.trim().isEmpty) {
      setState(() {
        _result = '';
        _error = null;
      });
      return;
    }

    try {
      final result = _isJsonToToml ? jsonToToml(input) : tomlToJson(input);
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

  void _swapDirection() {
    setState(() {
      _direction = _isJsonToToml
          ? JsonTomlDirection.tomlToJson
          : JsonTomlDirection.jsonToToml;
      if (_result.isNotEmpty) {
        _inputController.text = _result;
      }
    });
    _convert();
  }

  void _clear() {
    _inputController.clear();
    _convert();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedButton<JsonTomlDirection>(
          segments: const [
            ButtonSegment(
              value: JsonTomlDirection.jsonToToml,
              label: Text('JSON → TOML'),
            ),
            ButtonSegment(
              value: JsonTomlDirection.tomlToJson,
              label: Text('TOML → JSON'),
            ),
          ],
          selected: {_direction},
          onSelectionChanged: (selection) {
            setState(() => _direction = selection.first);
            _convert();
          },
          showSelectedIcon: false,
        ),
        const SizedBox(height: 21),
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 570;
            final input = _JsonTomlInputPane(
              label: _inputLabel,
              controller: _inputController,
              hint: _inputHint,
              onChanged: (_) => _convert(),
              error: _error,
            );
            final output = _JsonTomlOutputPane(
              label: _outputLabel,
              value: _result,
              onCopy: _result.isEmpty ? null : () => copyText(context, _result),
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
            const Icon(Icons.bolt_rounded, size: 15, color: AppColors.green),
            const SizedBox(width: 5),
            const Expanded(
              child: Text(
                'Converts as you type · works entirely in your browser',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ),
            TextButton.icon(
              onPressed: _result.isEmpty ? null : _swapDirection,
              icon: const Icon(Icons.swap_horiz_rounded, size: 16),
              label: const Text('Swap'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.muted,
                textStyle: const TextStyle(fontSize: 12),
              ),
            ),
            TextButton.icon(
              onPressed: _clear,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Clear'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.muted,
                textStyle: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _JsonTomlInputPane extends StatelessWidget {
  const _JsonTomlInputPane({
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
        FieldLabel(label),
        const SizedBox(height: 9),
        TextField(
          key: const ValueKey('json-toml-input'),
          controller: controller,
          onChanged: onChanged,
          minLines: 8,
          maxLines: 8,
          style: const TextStyle(
            color: AppColors.ink,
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
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _JsonTomlOutputPane extends StatelessWidget {
  const _JsonTomlOutputPane({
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
            Expanded(child: FieldLabel(label)),
            IconButton(
              tooltip: 'Copy result',
              onPressed: onCopy,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.content_copy_rounded, size: 16),
              color: AppColors.muted,
            ),
          ],
        ),
        const SizedBox(height: 1),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 196),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.outputSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: value.isEmpty
              ? const Text(
                  'Your result will appear here...',
                  style: TextStyle(color: AppColors.inputHint, fontSize: 13),
                )
              : SelectableText(
                  value,
                  style: const TextStyle(
                    color: AppColors.ink,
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
