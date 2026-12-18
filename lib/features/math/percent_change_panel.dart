import 'package:flutter/material.dart';

import '../../converters.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_chrome.dart';

class PercentChangePanel extends StatefulWidget {
  const PercentChangePanel({super.key});

  @override
  State<PercentChangePanel> createState() => _PercentChangePanelState();
}

class _PercentChangePanelState extends State<PercentChangePanel> {
  final _number1Controller = TextEditingController();
  final _number2Controller = TextEditingController();
  String? _result;
  String? _error;

  @override
  void dispose() {
    _number1Controller.dispose();
    _number2Controller.dispose();
    super.dispose();
  }

  void _calculate() {
    final number1Text = _number1Controller.text.trim();
    final number2Text = _number2Controller.text.trim();
    if (number1Text.isEmpty || number2Text.isEmpty) {
      setState(() {
        _result = null;
        _error = null;
      });
      return;
    }

    final number1 = double.tryParse(number1Text);
    final number2 = double.tryParse(number2Text);
    if (number1 == null || number2 == null) {
      setState(() {
        _result = null;
        _error = 'Enter valid numbers in both fields.';
      });
      return;
    }

    try {
      final change = percentChange(number1, number2);
      setState(() {
        _result = '${change.toStringAsFixed(2)}%';
        _error = null;
      });
    } on FormatException catch (error) {
      setState(() {
        _result = null;
        _error = error.message.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 360;
            final number1 = _NumberInput(
              label: 'Number 1 (starting value)',
              hint: 'e.g. 80',
              controller: _number1Controller,
              keyName: 'percent-change-number1',
              onChanged: (_) => _calculate(),
            );
            final number2 = _NumberInput(
              label: 'Number 2 (new value)',
              hint: 'e.g. 100',
              controller: _number2Controller,
              keyName: 'percent-change-number2',
              onChanged: (_) => _calculate(),
            );
            if (stacked) {
              return Column(
                children: [number1, const SizedBox(height: 15), number2],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: number1),
                const SizedBox(width: 14),
                Expanded(child: number2),
              ],
            );
          },
        ),
        if (_error != null) ...[
          const SizedBox(height: 9),
          Text(
            _error!,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
        const SizedBox(height: 22),
        const FieldLabel('Percent change'),
        const SizedBox(height: 9),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.outputSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: _result == null
              ? const Text(
                  'Enter both numbers to calculate the change.',
                  style: TextStyle(color: AppColors.inputHint, fontSize: 13),
                )
              : SelectableText(
                  _result!,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        const SizedBox(height: 11),
        const Text(
          '((number 2 − number 1) ÷ number 1) × 100',
          style: TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}

class _NumberInput extends StatelessWidget {
  const _NumberInput({
    required this.label,
    required this.hint,
    required this.controller,
    required this.keyName,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final String keyName;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        const SizedBox(height: 8),
        TextField(
          key: ValueKey(keyName),
          controller: controller,
          onChanged: onChanged,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 13,
            fontFamily: 'monospace',
          ),
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}
