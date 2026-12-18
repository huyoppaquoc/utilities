import 'package:flutter/material.dart';

import '../../converters.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_chrome.dart';

enum _TimeDirection { timestampToDate, dateToTimestamp }

enum _DifferenceKind { dates, times }

class TimeUtilityPanel extends StatefulWidget {
  const TimeUtilityPanel({super.key});

  @override
  State<TimeUtilityPanel> createState() => _TimeUtilityPanelState();
}

class _TimeUtilityPanelState extends State<TimeUtilityPanel> {
  late final TextEditingController _inputController;
  _TimeDirection _direction = _TimeDirection.timestampToDate;
  EpochUnit _unit = EpochUnit.automatic;
  List<(String, String)> _results = [];
  String? _error;
  final TextEditingController _startDateController = TextEditingController(
    text: '2024-01-01',
  );
  final TextEditingController _endDateController = TextEditingController(
    text: '2024-01-31',
  );
  final TextEditingController _startTimeController = TextEditingController(
    text: '09:00:00',
  );
  final TextEditingController _endTimeController = TextEditingController(
    text: '17:30:00',
  );
  _DifferenceKind _differenceKind = _DifferenceKind.dates;
  String? _differenceResult;
  String? _differenceError;

  bool get _timestampToDate => _direction == _TimeDirection.timestampToDate;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController(
      text: (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString(),
    );
    _convert();
    _calculateDifference();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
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
              ('Local time', _formatDateTime(local)),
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

  void _calculateDifference() {
    try {
      final difference = switch (_differenceKind) {
        _DifferenceKind.dates => calendarDaysBetween(
          _startDateController.text,
          _endDateController.text,
        ),
        _DifferenceKind.times => secondsBetweenTimes(
          _startTimeController.text,
          _endTimeController.text,
        ),
      };
      final unit = _differenceKind == _DifferenceKind.dates
          ? (difference.abs() == 1 ? 'day' : 'days')
          : (difference.abs() == 1 ? 'second' : 'seconds');
      setState(() {
        _differenceResult = '$difference $unit';
        _differenceError = null;
      });
    } on FormatException catch (error) {
      setState(() {
        _differenceResult = null;
        _differenceError = error.message.toString();
      });
    }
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
              child: FieldLabel(
                _timestampToDate ? 'Unix timestamp' : 'Date and time',
              ),
            ),
            if (_timestampToDate)
              DropdownButton<EpochUnit>(
                value: _unit,
                underline: const SizedBox.shrink(),
                borderRadius: BorderRadius.circular(12),
                style: const TextStyle(
                  color: AppColors.ink,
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
            color: AppColors.ink,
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
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
        const SizedBox(height: 23),
        FieldLabel(_timestampToDate ? 'Date and time' : 'Unix timestamps'),
        const SizedBox(height: 10),
        if (_results.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.outputSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.line),
            ),
            child: const Text(
              'Converted values will appear here...',
              style: TextStyle(color: AppColors.inputHint, fontSize: 13),
            ),
          )
        else
          for (final (label, value) in _results)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _TimeResult(
                label: label,
                value: value,
                onCopy: () => copyText(context, value),
              ),
            ),
        const SizedBox(height: 7),
        const Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 15, color: AppColors.green),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'Dates without a timezone use your local time. Conversion stays in your browser.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 27),
        const Divider(height: 1, color: AppColors.line),
        const SizedBox(height: 22),
        const FieldLabel('Date and time difference'),
        const SizedBox(height: 12),
        SegmentedButton<_DifferenceKind>(
          segments: const [
            ButtonSegment(
              value: _DifferenceKind.dates,
              label: Text('Date difference'),
            ),
            ButtonSegment(
              value: _DifferenceKind.times,
              label: Text('Time difference'),
            ),
          ],
          selected: {_differenceKind},
          onSelectionChanged: (selection) {
            setState(() => _differenceKind = selection.first);
            _calculateDifference();
          },
          showSelectedIcon: false,
        ),
        const SizedBox(height: 16),
        if (_differenceKind == _DifferenceKind.dates) ...[
          _DifferenceInput(
            label: 'Start date',
            hint: 'YYYY-MM-DD',
            controller: _startDateController,
            keyName: 'start-date-input',
            onChanged: (_) => _calculateDifference(),
          ),
          const SizedBox(height: 12),
          _DifferenceInput(
            label: 'End date',
            hint: 'YYYY-MM-DD',
            controller: _endDateController,
            keyName: 'end-date-input',
            onChanged: (_) => _calculateDifference(),
          ),
        ] else ...[
          _DifferenceInput(
            label: 'Start time',
            hint: 'HH:mm:ss',
            controller: _startTimeController,
            keyName: 'start-time-input',
            onChanged: (_) => _calculateDifference(),
          ),
          const SizedBox(height: 12),
          _DifferenceInput(
            label: 'End time',
            hint: 'HH:mm:ss',
            controller: _endTimeController,
            keyName: 'end-time-input',
            onChanged: (_) => _calculateDifference(),
          ),
        ],
        if (_differenceError != null) ...[
          const SizedBox(height: 8),
          Text(
            _differenceError!,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
        const SizedBox(height: 18),
        const FieldLabel('Difference (end − start)'),
        const SizedBox(height: 10),
        if (_differenceResult != null)
          _TimeResult(
            label: _differenceKind == _DifferenceKind.dates
                ? 'Calendar days'
                : 'Seconds',
            value: _differenceResult!,
            onCopy: () => copyText(context, _differenceResult!),
          ),
      ],
    );
  }
}

class _DifferenceInput extends StatelessWidget {
  const _DifferenceInput({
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
          keyboardType: TextInputType.datetime,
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
        color: AppColors.outputSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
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
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: const TextStyle(
                    color: AppColors.ink,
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
            color: AppColors.muted,
          ),
        ],
      ),
    );
  }
}

String _secondsString(DateTime date) {
  return (date.millisecondsSinceEpoch / 1000).toStringAsFixed(3);
}

String _formatDateTime(DateTime date) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  String threeDigits(int value) => value.toString().padLeft(3, '0');

  final datePart =
      '${date.year.toString().padLeft(4, '0')}-${twoDigits(date.month)}-${twoDigits(date.day)}';
  final timePart =
      '${twoDigits(date.hour)}:${twoDigits(date.minute)}:${twoDigits(date.second)}.${threeDigits(date.millisecond)}';
  final offset = date.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final absoluteOffset = offset.abs();
  return '$datePart $timePart UTC$sign${twoDigits(absoluteOffset.inHours)}:${twoDigits(absoluteOffset.inMinutes % 60)}';
}
