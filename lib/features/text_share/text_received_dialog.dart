import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/localization/localized_text.dart';
import '../../core/networking/text_message_broker.dart';
import '../../core/networking/protocol.dart';

class TextReceivedDialog extends StatefulWidget {
  const TextReceivedDialog({required this.message, super.key});

  final IncomingTextMessage message;

  @override
  State<TextReceivedDialog> createState() => _TextReceivedDialogState();
}

class _TextReceivedDialogState extends State<TextReceivedDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.message.text);
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _copyText() async {
    await Clipboard.setData(ClipboardData(text: _controller.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: const Text('Copied to clipboard.')));
  }

  @override
  Widget build(BuildContext context) {
    final sender = widget.message.senderDeviceName?.trim();
    final senderLabel = sender == null || sender.isEmpty
        ? 'Nearby device'
        : sender;

    return AlertDialog(
      title: const Text('Text Received'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('From $senderLabel'),
              const SizedBox(height: 12),
              const Text('Edit the text if needed, then copy it.'),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.multiline,
                minLines: 5,
                maxLines: 12,
                decoration: InputDecoration(
                  labelText: AppLocalizations.translate(
                    context,
                    'Received text',
                  ),
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${utf8.encode(_controller.text).length} / $maxBifrostTextBytes bytes',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.end,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: _copyText,
          icon: const Icon(Icons.copy_outlined),
          label: const Text('Copy'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
