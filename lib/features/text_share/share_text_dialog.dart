import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' hide Text;

import '../../core/localization/app_localizations.dart';
import '../../core/localization/localized_text.dart';
import '../../core/networking/bifrost_client.dart';
import '../../core/networking/device_runtime.dart';
import '../../core/networking/discovery.dart';
import '../../core/networking/discovery_service.dart';
import '../../core/networking/protocol.dart';

typedef NearbyTextDeviceDiscovery = Future<List<BifrostDevice>> Function();
typedef TextMessageSender = Future<void> Function(
  BifrostDevice device,
  String text,
);

class ShareTextDialog extends StatefulWidget {
  const ShareTextDialog({this.discoverDevices, this.sendText, super.key});

  final NearbyTextDeviceDiscovery? discoverDevices;
  final TextMessageSender? sendText;

  @override
  State<ShareTextDialog> createState() => _ShareTextDialogState();
}

class _ShareTextDialogState extends State<ShareTextDialog> {
  final _controller = TextEditingController();
  final _discovery = BifrostDiscoveryService();
  final _client = BifrostClient();
  List<BifrostDevice> _devices = const [];
  String? _selectedDeviceId;
  bool _searching = false;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshDevices());
  }

  @override
  void dispose() {
    _controller.dispose();
    _client.close();
    super.dispose();
  }

  BifrostDevice? get _selectedDevice {
    for (final device in _devices) {
      if (device.id == _selectedDeviceId) return device;
    }
    return null;
  }

  Future<List<BifrostDevice>> _findNearbyDevices() async {
    final runtime = BifrostDeviceRuntime.instance;
    await runtime.ensureStarted();
    return _discovery.discover(
      localDeviceId: runtime.deviceId,
      timeout: const Duration(seconds: 2),
    );
  }

  Future<void> _refreshDevices() async {
    if (_searching || _sending) return;
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final devices = List<BifrostDevice>.of(
        await (widget.discoverDevices?.call() ?? _findNearbyDevices()),
      )..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      if (!mounted) return;
      setState(() {
        _devices = devices;
        if (!devices.any((device) => device.id == _selectedDeviceId)) {
          _selectedDeviceId = devices.length == 1 ? devices.single.id : null;
        }
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = 'Could not search for nearby devices. Check your network and try again.';
      });
    }
  }

  Future<void> _send() async {
    final device = _selectedDevice;
    final text = _controller.text;
    final byteLength = utf8.encode(text).length;
    if (device == null ||
        text.trim().isEmpty ||
        byteLength > maxBifrostTextBytes) {
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      if (widget.sendText != null) {
        await widget.sendText!(device, text);
      } else {
        final runtime = BifrostDeviceRuntime.instance;
        await _client.sendText(
          server: device.baseUri,
          text: text,
          senderDeviceId: runtime.deviceId,
          senderDeviceName: runtime.deviceName,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } on UnsupportedError {
      if (mounted) {
        setState(() {
          _error = 'The selected device needs a Bifrost update before it can receive text.';
        });
      }
    } on SocketException {
      if (mounted) {
        setState(() {
          _error = 'Could not reach that device. Keep both devices on the same local network and Bifrost running.';
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _error = 'Sending timed out. Check the other device and try again.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Text could not be sent. Please try again.';
        });
      }
    } finally {
      if (mounted && _sending) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = utf8.encode(_controller.text).length;
    final selected = _selectedDevice;
    final canSend =
        selected != null &&
        _controller.text.trim().isNotEmpty &&
        bytes <= maxBifrostTextBytes &&
        !_sending;

    return AlertDialog(
      title: const Text('Share text'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                autofocus: true,
                keyboardType: TextInputType.multiline,
                minLines: 4,
                maxLines: 8,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: AppLocalizations.translate(
                    context,
                    'Text to share',
                  ),
                  hintText: AppLocalizations.translate(
                    context,
                    'Type your text here',
                  ),
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$bytes / $maxBifrostTextBytes bytes',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: bytes > maxBifrostTextBytes
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
                textAlign: TextAlign.end,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: Text('Send to a nearby device')),
                  IconButton(
                    tooltip: AppLocalizations.translate(
                      context,
                      'Refresh devices',
                    ),
                    onPressed: _searching || _sending ? null : _refreshDevices,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              if (_searching)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_devices.isEmpty)
                Text(
                  'No nearby Bifrost devices found. Connect both devices to the same local network, then refresh.',
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 190),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _devices.length,
                    itemBuilder: (context, index) {
                      final device = _devices[index];
                      final isSelected = device.id == _selectedDeviceId;
                      return ListTile(
                        key: ValueKey('share-text-device-${device.id}'),
                        dense: true,
                        selected: isSelected,
                        leading: Icon(
                          device.type == 'windows'
                              ? Icons.desktop_windows_outlined
                              : Icons.phone_android_outlined,
                        ),
                        title: Text(device.name),
                        subtitle: Text(
                          '${device.type} · ${device.host}',
                          localized: false,
                        ),
                        trailing: Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                        ),
                        onTap: _sending
                            ? null
                            : () =>
                                  setState(() => _selectedDeviceId = device.id),
                      );
                    },
                  ),
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Both devices must be on the same local network. Text is sent without end-to-end encryption.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: canSend ? _send : null,
          icon: _sending
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_outlined),
          label: Text(_sending ? 'Sending…' : 'Send'),
        ),
      ],
    );
  }
}
