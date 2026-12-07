import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bifrost/core/networking/discovery.dart';
import 'package:bifrost/features/text_share/share_text_dialog.dart';

void main() {
  testWidgets('composer sends entered text to the selected nearby device', (
    tester,
  ) async {
    final devices = [
      const BifrostDevice(
        id: 'peer-a',
        name: 'Bifrost Laptop',
        type: 'windows',
        host: '192.168.1.20',
        port: 43821,
      ),
      const BifrostDevice(
        id: 'peer-b',
        name: 'Bifrost Phone',
        type: 'android',
        host: '192.168.1.21',
        port: 43821,
      ),
    ];
    String? sentText;
    String? recipientId;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                showDialog<bool>(
                  context: context,
                  builder: (_) => ShareTextDialog(
                    discoverDevices: () async => devices,
                    sendText: (device, text) async {
                      recipientId = device.id;
                      sentText = text;
                    },
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Share text'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Hello from Bifrost');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('share-text-device-peer-b')));
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(recipientId, 'peer-b');
    expect(sentText, 'Hello from Bifrost');
    expect(find.text('Share text'), findsNothing);
  });
}
