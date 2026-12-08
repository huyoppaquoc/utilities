import 'package:flutter/material.dart';

import '../../converters.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_chrome.dart';

class TextUtilityPanel extends StatefulWidget {
  const TextUtilityPanel({super.key, required this.kind});

  final TextUtilityKind kind;

  @override
  State<TextUtilityPanel> createState() => _TextUtilityPanelState();
}

class _TextUtilityPanelState extends State<TextUtilityPanel> {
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
        FieldLabel(label),
        const SizedBox(height: 9),
        TextField(
          key: key,
          controller: controller,
          onChanged: onChanged,
          minLines: 6,
          maxLines: 6,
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
          constraints: const BoxConstraints(minHeight: 164),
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
