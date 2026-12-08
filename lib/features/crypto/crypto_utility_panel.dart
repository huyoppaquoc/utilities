import 'package:flutter/material.dart';

import '../../converters.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_chrome.dart';

enum CryptoUtilityKind { aes, hashes, hmac }

class CryptoUtilityPanel extends StatefulWidget {
  const CryptoUtilityPanel({super.key, required this.kind});

  final CryptoUtilityKind kind;

  @override
  State<CryptoUtilityPanel> createState() => _CryptoUtilityPanelState();
}

class _CryptoUtilityPanelState extends State<CryptoUtilityPanel> {
  final _inputController = TextEditingController();
  final _keyController = TextEditingController();
  final _ivController = TextEditingController();
  bool _isEncrypt = true;
  HashKind _hashKind = HashKind.sha256;
  CryptoKeyFormat _keyFormat = CryptoKeyFormat.text;
  CryptoKeyFormat _ivFormat = CryptoKeyFormat.text;
  AesKeyLength _keyLength = AesKeyLength.bits256;
  String _result = '';
  String? _error;

  @override
  void dispose() {
    _inputController.dispose();
    _keyController.dispose();
    _ivController.dispose();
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
      final result = switch (widget.kind) {
        CryptoUtilityKind.aes => _aes(input),
        CryptoUtilityKind.hashes => _hash(input),
        CryptoUtilityKind.hmac => hmacSha256Hex(input, _keyController.text),
      };
      if (result is Future<String>) {
        result
            .then((value) {
              if (!mounted) return;
              setState(() {
                _result = value;
                _error = null;
              });
            })
            .catchError((Object error) {
              if (!mounted) return;
              setState(() {
                _result = '';
                _error = error is FormatException
                    ? error.message.toString()
                    : error.toString();
              });
            });
      } else {
        setState(() {
          _result = result as String;
          _error = null;
        });
      }
    } on FormatException catch (error) {
      setState(() {
        _result = '';
        _error = error.message.toString();
      });
    }
  }

  Object _aes(String input) {
    return _isEncrypt
        ? encryptAesCbc(
            plaintext: input,
            key: _keyController.text,
            iv: _ivController.text,
            keyFormat: _keyFormat,
            ivFormat: _ivFormat,
            keyLength: _keyLength,
          )
        : decryptAesCbc(
            ciphertextHex: input,
            key: _keyController.text,
            iv: _ivController.text,
            keyFormat: _keyFormat,
            ivFormat: _ivFormat,
            keyLength: _keyLength,
          );
  }

  String _hash(String input) {
    return _hashKind == HashKind.sha1 ? sha1Hex(input) : sha256Hex(input);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.kind == CryptoUtilityKind.aes)
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Encrypt')),
              ButtonSegment(value: false, label: Text('Decrypt')),
            ],
            selected: {_isEncrypt},
            onSelectionChanged: (selection) {
              setState(() => _isEncrypt = selection.first);
              _convert();
            },
            showSelectedIcon: false,
          )
        else if (widget.kind == CryptoUtilityKind.hashes)
          SegmentedButton<HashKind>(
            segments: const [
              ButtonSegment(value: HashKind.sha1, label: Text('SHA-1')),
              ButtonSegment(value: HashKind.sha256, label: Text('SHA-256')),
            ],
            selected: {_hashKind},
            onSelectionChanged: (selection) {
              setState(() => _hashKind = selection.first);
              _convert();
            },
            showSelectedIcon: false,
          ),
        const SizedBox(height: 21),
        if (widget.kind == CryptoUtilityKind.aes) _aesOptions(),
        if (widget.kind == CryptoUtilityKind.hmac) ...[
          FieldLabel('Secret key'),
          const SizedBox(height: 9),
          TextField(
            controller: _keyController,
            onChanged: (_) => _convert(),
            decoration: const InputDecoration(hintText: 'Enter a secret key'),
          ),
          const SizedBox(height: 17),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 570;
            final input = _CryptoTextPane(
              label: widget.kind == CryptoUtilityKind.aes
                  ? (_isEncrypt ? 'Plain text' : 'Ciphertext (hex)')
                  : 'Input text',
              controller: _inputController,
              hint: widget.kind == CryptoUtilityKind.aes
                  ? (_isEncrypt
                        ? 'Type or paste text...'
                        : 'Paste hexadecimal ciphertext...')
                  : 'Type or paste text...',
              onChanged: (_) => _convert(),
              error: _error,
            );
            final output = _CryptoOutputPane(
              label: 'Result',
              value: _result,
              onCopy: _result.isEmpty ? null : () => copyText(context, _result),
            );
            return stacked
                ? Column(children: [input, const SizedBox(height: 17), output])
                : Row(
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
                'Processing stays entirely in your browser',
                style: TextStyle(color: AppColors.muted, fontSize: 11),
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

  Widget _aesOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<AesKeyLength>(
                initialValue: _keyLength,
                decoration: const InputDecoration(labelText: 'AES key length'),
                items: const [
                  DropdownMenuItem(
                    value: AesKeyLength.bits128,
                    child: Text('AES-128'),
                  ),
                  DropdownMenuItem(
                    value: AesKeyLength.bits192,
                    child: Text('AES-192'),
                  ),
                  DropdownMenuItem(
                    value: AesKeyLength.bits256,
                    child: Text('AES-256'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _keyLength = value);
                  _convert();
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<CryptoKeyFormat>(
                initialValue: _keyFormat,
                decoration: const InputDecoration(labelText: 'Key format'),
                items: const [
                  DropdownMenuItem(
                    value: CryptoKeyFormat.text,
                    child: Text('Text'),
                  ),
                  DropdownMenuItem(
                    value: CryptoKeyFormat.hex,
                    child: Text('Hex'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _keyFormat = value);
                  _convert();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _keyController,
          onChanged: (_) => _convert(),
          decoration: const InputDecoration(hintText: 'Enter key'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ivController,
                onChanged: (_) => _convert(),
                decoration: const InputDecoration(hintText: 'Enter 16-byte IV'),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 120,
              child: DropdownButtonFormField<CryptoKeyFormat>(
                initialValue: _ivFormat,
                decoration: const InputDecoration(labelText: 'IV format'),
                items: const [
                  DropdownMenuItem(
                    value: CryptoKeyFormat.text,
                    child: Text('Text'),
                  ),
                  DropdownMenuItem(
                    value: CryptoKeyFormat.hex,
                    child: Text('Hex'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _ivFormat = value);
                  _convert();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 17),
      ],
    );
  }
}

enum HashKind { sha1, sha256 }

class _CryptoTextPane extends StatelessWidget {
  const _CryptoTextPane({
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
          decoration: InputDecoration(hintText: hint),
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

class _CryptoOutputPane extends StatelessWidget {
  const _CryptoOutputPane({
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
