import 'package:flutter/material.dart';

import '../../converters.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_chrome.dart';

class UrlParameterPanel extends StatefulWidget {
  const UrlParameterPanel({super.key});

  @override
  State<UrlParameterPanel> createState() => _UrlParameterPanelState();
}

class _UrlParameterPanelState extends State<UrlParameterPanel> {
  final _inputController = TextEditingController();
  ParsedUrl? _parsed;
  String? _error;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _parse() {
    final input = _inputController.text;
    if (input.trim().isEmpty) {
      setState(() {
        _parsed = null;
        _error = null;
      });
      return;
    }

    try {
      final parsed = parseUrlParameters(input);
      setState(() {
        _parsed = parsed;
        _error = null;
      });
    } on FormatException catch (error) {
      setState(() {
        _parsed = null;
        _error = error.message.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final parsed = _parsed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: FieldLabel('URL or query string')),
            TextButton.icon(
              onPressed: () {
                _inputController.clear();
                _parse();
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
        const SizedBox(height: 9),
        TextField(
          key: const ValueKey('url-params-input'),
          controller: _inputController,
          onChanged: (_) => _parse(),
          minLines: 3,
          maxLines: 3,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 13,
            height: 1.5,
            fontFamily: 'monospace',
          ),
          decoration: const InputDecoration(
            hintText:
                'Paste a URL or query string, e.g. https://example.com/search?q=flutter&page=2',
            alignLabelWithHint: true,
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 7),
          Text(
            _error!,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
        const SizedBox(height: 23),
        if (parsed == null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.outputSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.line),
            ),
            child: const Text(
              'Parsed parameters will appear here...',
              style: TextStyle(color: AppColors.inputHint, fontSize: 13),
            ),
          )
        else ...[
          _SectionHeader(
            label: 'URL parts',
            onCopy: () => copyText(context, parsed.base),
          ),
          const SizedBox(height: 10),
          _UrlPartsTable(parsed: parsed),
          const SizedBox(height: 22),
          _SectionHeader(
            label: 'Query parameters (${parsed.parameters.length})',
            onCopy: parsed.parameters.isEmpty
                ? null
                : () => copyText(context, parsed.queryString),
            copyLabel: 'Copy query string',
          ),
          const SizedBox(height: 10),
          if (parsed.parameters.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.outputSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: const Text(
                'No query parameters found.',
                style: TextStyle(color: AppColors.inputHint, fontSize: 13),
              ),
            )
          else
            _ParametersTable(parameters: parsed.parameters),
          const SizedBox(height: 22),
          _SectionHeader(
            label: 'As JSON',
            onCopy: parsed.parameters.isEmpty
                ? null
                : () =>
                      copyText(context, urlParametersToJson(parsed.parameters)),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.outputSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.line),
            ),
            child: parsed.parameters.isEmpty
                ? const Text(
                    '{}',
                    style: TextStyle(
                      color: AppColors.inputHint,
                      fontSize: 13,
                      fontFamily: 'monospace',
                    ),
                  )
                : SelectableText(
                    urlParametersToJson(parsed.parameters),
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 13,
                      height: 1.5,
                      fontFamily: 'monospace',
                    ),
                  ),
          ),
        ],
        const SizedBox(height: 14),
        const Row(
          children: [
            Icon(Icons.bolt_rounded, size: 15, color: AppColors.green),
            SizedBox(width: 5),
            Expanded(
              child: Text(
                'Names and values are decoded (+ becomes a space) · works entirely in your browser',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.onCopy,
    this.copyLabel = 'Copy',
  });

  final String label;
  final VoidCallback? onCopy;
  final String copyLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: FieldLabel(label)),
        TextButton.icon(
          onPressed: onCopy,
          icon: const Icon(Icons.content_copy_rounded, size: 15),
          label: Text(copyLabel),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.muted,
            textStyle: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _UrlPartsTable extends StatelessWidget {
  const _UrlPartsTable({required this.parsed});

  final ParsedUrl parsed;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      if (parsed.isFullUrl) ...[
        ('Scheme', parsed.scheme),
        ('Host', parsed.host),
        if (parsed.port != null) ('Port', '${parsed.port}'),
      ],
      ('Path', parsed.path.isEmpty ? '—' : parsed.path),
      if (parsed.fragment.isNotEmpty) ('Fragment', parsed.fragment),
    ];
    return _KeyValueTable(rows: rows, emptyMessage: 'No URL parts to show.');
  }
}

class _ParametersTable extends StatelessWidget {
  const _ParametersTable({required this.parameters});

  final List<UrlParameter> parameters;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.outputSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < parameters.length; index++) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: SelectableText(
                      parameters[index].name,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: SelectableText(
                      parameters[index].hasValue
                          ? parameters[index].value
                          : '—',
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 13,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _KeyValueTable extends StatelessWidget {
  const _KeyValueTable({required this.rows, required this.emptyMessage});

  final List<(String, String)> rows;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.outputSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
        ),
        child: Text(
          emptyMessage,
          style: const TextStyle(color: AppColors.inputHint, fontSize: 13),
        ),
      );
    }
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.outputSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.line),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 84,
                    child: Text(
                      rows[index].$1,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SelectableText(
                      rows[index].$2,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 13,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
