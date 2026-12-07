import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bifrost/core/networking/text_message_broker.dart';
import 'package:bifrost/features/text_share/text_received_dialog.dart';

void main() {
  testWidgets('received text can be edited and copied', (tester) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const TextReceivedDialog(
                  message: IncomingTextMessage(
                    text: 'Original message',
                    senderDeviceName: 'Bifrost Phone',
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Text Received'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Edited before copying');
    await tester.pump();
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();

    expect(copiedText, 'Edited before copying');
    expect(find.text('Text Received'), findsOneWidget);
  });
}
