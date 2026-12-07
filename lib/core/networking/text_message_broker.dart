import 'dart:async';

class IncomingTextMessage {
  const IncomingTextMessage({
    required this.text,
    this.senderDeviceId,
    this.senderDeviceName,
  });

  final String text;
  final String? senderDeviceId;
  final String? senderDeviceName;
}

class BifrostTextMessageBroker {
  BifrostTextMessageBroker._();

  static final instance = BifrostTextMessageBroker._();

  final StreamController<IncomingTextMessage> _events =
      StreamController<IncomingTextMessage>.broadcast();

  Stream<IncomingTextMessage> get messages => _events.stream;

  void receive({
    required String text,
    String? senderDeviceId,
    String? senderDeviceName,
  }) {
    _events.add(
      IncomingTextMessage(
        text: text,
        senderDeviceId: senderDeviceId,
        senderDeviceName: senderDeviceName,
      ),
    );
  }
}
