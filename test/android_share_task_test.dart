import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android share and launcher intents reuse one MainActivity task', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final activity = RegExp(
      r'<activity\b(?=[^>]*android:name="\.MainActivity")[^>]*>[\s\S]*?</activity>',
    ).firstMatch(manifest)?.group(0);

    expect(activity, isNotNull);
    expect(activity, contains('android:launchMode="singleTask"'));
    expect(activity, isNot(contains('android:taskAffinity=""')));
    expect(activity, contains('android.intent.action.MAIN'));
    expect(activity, contains('android.intent.action.SEND'));
    expect(activity, contains('android.intent.action.SEND_MULTIPLE'));
  });
}
