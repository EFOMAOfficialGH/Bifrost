import 'dart:io';

import 'package:flutter/services.dart';

class DiscoveryMulticastLock {
  DiscoveryMulticastLock._(this._token);

  static const _channel = MethodChannel('bifrost/discovery');
  static int _nextToken = 0;

  final String _token;
  bool _released = false;

  static Future<DiscoveryMulticastLock?> acquire() async {
    if (!Platform.isAndroid) return null;

    final token = '${DateTime.now().microsecondsSinceEpoch}-${_nextToken++}';
    try {
      await _channel.invokeMethod<void>('acquireMulticastLock', {
        'token': token,
      });
      return DiscoveryMulticastLock._(token);
    } on MissingPluginException {
      // Keep broadcast discovery available if the native channel is absent.
      return null;
    } on PlatformException {
      // Multicast is an optimization; unicast/broadcast fallbacks may still work.
      return null;
    }
  }

  Future<void> release() async {
    if (_released) return;
    _released = true;
    try {
      await _channel.invokeMethod<void>('releaseMulticastLock', {
        'token': _token,
      });
    } on MissingPluginException {
      // The platform may have torn down its channel during shutdown.
    } on PlatformException {
      // Android releases outstanding multicast locks when the process exits.
    }
  }
}
