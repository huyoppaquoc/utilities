import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_chrome.dart';
import 'qr_download.dart';

enum QrErrorCorrection { low, medium, quartile, high }

extension QrErrorCorrectionDetails on QrErrorCorrection {
  String get label => switch (this) {
    QrErrorCorrection.low => 'Low (L)',
    QrErrorCorrection.medium => 'Medium (M)',
    QrErrorCorrection.quartile => 'Quartile (Q)',
    QrErrorCorrection.high => 'High (H)',
  };

  int get level => switch (this) {
    QrErrorCorrection.low => QrErrorCorrectLevel.L,
    QrErrorCorrection.medium => QrErrorCorrectLevel.M,
    QrErrorCorrection.quartile => QrErrorCorrectLevel.Q,
    QrErrorCorrection.high => QrErrorCorrectLevel.H,
  };
}

class QrUtilityPanel extends StatefulWidget {
  const QrUtilityPanel({super.key});

  @override
  State<QrUtilityPanel> createState() => _QrUtilityPanelState();
}

class _QrUtilityPanelState extends State<QrUtilityPanel> {
  final _inputController = TextEditingController();
  QrErrorCorrection _errorCorrection = QrErrorCorrection.medium;
  Color _foreground = Colors.black;
  Color _background = Colors.white;
  double _exportSize = 1024;
  bool _isDownloading = false;

  static const _foregroundPresets = <(String, Color)>[
    ('Black', Colors.black),
    ('Green', AppColors.green),
    ('Navy', Color(0xFF1B3A5C)),
    ('Burgundy', Color(0xFF7A1F2B)),
  ];

  static const _backgroundPresets = <(String, Color)>[
    ('White', Colors.white),
    ('Cream', Color(0xFFFFF8E7)),
    ('Pale green', AppColors.greenPale),
    ('Transparent', Colors.transparent),
  ];

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  String get _data => _inputController.text;

  bool get _hasData => _data.isNotEmpty;

  QrEyeStyle get _eyeStyle => QrEyeStyle(
    eyeShape: QrEyeShape.square,
    color: _foreground,
  );

  QrDataModuleStyle get _dataModuleStyle => QrDataModuleStyle(
    dataModuleShape: QrDataModuleShape.square,
    color: _foreground,
  );

  Future<void> _downloadPng() async {
    if (!_hasData || _isDownloading) return;
    setState(() => _isDownloading = true);
    try {
      final painter = QrPainter(
        data: _data,
        version: QrVersions.auto,
        errorCorrectionLevel: _errorCorrection.level,
        gapless: true,
        eyeStyle: _eyeStyle,
        dataModuleStyle: _dataModuleStyle,
      );
      final byteData = await painter.toImageData(
        _exportSize,
        format: ui.ImageByteFormat.png,
      );
      if (!mounted) return;
      final bytes = byteData?.buffer.asUint8List();
      if (bytes == null || bytes.isEmpty) {
        _showMessage('Could not generate the QR image. Try shorter text.');
        return;
      }
      downloadQrPng(bytes);
      _showMessage('QR code downloaded');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not generate the QR image. Try shorter text.');
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _copyText() {
    if (!_hasData) return;
    copyText(context, _data);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 570;
            final input = _buildInputPane();
            final preview = _buildPreviewPane();
            return stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [input, const SizedBox(height: 17), preview],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: input),
                      const SizedBox(width: 16),
                      Expanded(child: preview),
                    ],
                  );
          },
        ),
        const SizedBox(height: 17),
        _buildOptions(),
        const SizedBox(height: 14),
        Row(
          children: [
            const Icon(Icons.bolt_rounded, size: 15, color: AppColors.green),
            const SizedBox(width: 5),
            const Expanded(
              child: Text(
                'Generated locally · works entirely in your browser',
                style: TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                _inputController.clear();
                setState(() {});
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

  Widget _buildInputPane() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel('Text or URL'),
        const SizedBox(height: 9),
        TextField(
          key: const ValueKey('qr-input'),
          controller: _inputController,
          onChanged: (_) => setState(() {}),
          minLines: 6,
          maxLines: 6,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 13,
            height: 1.5,
            fontFamily: 'monospace',
          ),
          decoration: const InputDecoration(
            hintText: 'Type or paste text or a link...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          '${_data.length} character${_data.length == 1 ? '' : 's'}',
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildPreviewPane() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: FieldLabel('QR code')),
            IconButton(
              tooltip: 'Copy text',
              onPressed: _hasData ? _copyText : null,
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
          child: _hasData
              ? Center(
                  child: QrImageView(
                    key: const ValueKey('qr-preview'),
                    data: _data,
                    version: QrVersions.auto,
                    errorCorrectionLevel: _errorCorrection.level,
                    size: 220,
                    gapless: true,
                    backgroundColor: _background,
                    eyeStyle: _eyeStyle,
                    dataModuleStyle: _dataModuleStyle,
                    semanticsLabel: 'QR code for the entered text',
                    errorStateBuilder: (context, error) {
                      return const SizedBox(
                        width: 220,
                        height: 220,
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Text is too long for a QR code at this error correction level. Try shorter text or a lower level.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.error,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
              : const Center(
                  child: Text(
                    'Your QR code will appear here...',
                    style: TextStyle(
                      color: AppColors.inputHint,
                      fontSize: 13,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _hasData && !_isDownloading ? _downloadPng : null,
            icon: _isDownloading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.download_rounded, size: 18),
            label: Text(_isDownloading ? 'Generating...' : 'Download PNG'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<QrErrorCorrection>(
                initialValue: _errorCorrection,
                decoration: const InputDecoration(
                  labelText: 'Error correction',
                ),
                items: [
                  for (final level in QrErrorCorrection.values)
                    DropdownMenuItem(value: level, child: Text(level.label)),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _errorCorrection = value);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<double>(
                initialValue: _exportSize,
                decoration: const InputDecoration(labelText: 'Export size'),
                items: const [
                  DropdownMenuItem(value: 512, child: Text('512 × 512')),
                  DropdownMenuItem(value: 1024, child: Text('1024 × 1024')),
                  DropdownMenuItem(value: 2048, child: Text('2048 × 2048')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _exportSize = value);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 20,
          runSpacing: 12,
          children: [
            _ColorPicker(
              label: 'Foreground',
              presets: _foregroundPresets,
              selected: _foreground,
              onChanged: (color) => setState(() => _foreground = color),
            ),
            _ColorPicker(
              label: 'Background',
              presets: _backgroundPresets,
              selected: _background,
              onChanged: (color) => setState(() => _background = color),
            ),
          ],
        ),
      ],
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({
    required this.label,
    required this.presets,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<(String, Color)> presets;
  final Color selected;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (name, color) in presets) ...[
              Tooltip(
                message: name,
                child: InkWell(
                  onTap: () => onChanged(color),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color == Colors.transparent
                          ? Colors.white
                          : color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected == color
                            ? AppColors.green
                            : AppColors.line,
                        width: selected == color ? 2 : 1,
                      ),
                    ),
                    child: color == Colors.transparent
                        ? const Icon(
                            Icons.block_rounded,
                            size: 14,
                            color: AppColors.muted,
                          )
                        : selected == color
                        ? const Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    );
  }
}
