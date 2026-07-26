import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import 'network_monitor.dart';

/// Native Mobile (Android/iOS) & Desktop (macOS/Windows/Linux) network monitor
/// built with zero external plugins.
class IoNetworkMonitor implements NetworkMonitor {
  static const EventChannel _channel = EventChannel(
    'com.pcdsuites.app/network_stream',
  );

  final ConnectivityProbe _probe;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<dynamic>? _nativeSubscription;
  bool? _lastState;
  bool _disposed = false;

  IoNetworkMonitor({
    ConnectivityProbe? customProbe,
    String probeHost = 'example.com',
    Duration probeTimeout = const Duration(seconds: 3),
  }) : _probe = customProbe ??
            (() => _defaultDnsProbe(host: probeHost, timeout: probeTimeout)) {
    _attachNativeStreamIfAvailable();
  }

  static Future<bool> _defaultDnsProbe({
    required String host,
    required Duration timeout,
  }) async {
    try {
      final result = await InternetAddress.lookup(host).timeout(timeout);
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void _attachNativeStreamIfAvailable() {
    try {
      // Guard against pure-Dart headless tests where ServicesBinding is not initialized.
      ServicesBinding.instance;
      _nativeSubscription = _channel.receiveBroadcastStream().listen(
        (dynamic event) {
          if (event == true) {
            // Native OS interface came up -> verify actual external reachability.
            unawaited(checkConnectivity());
          } else {
            _emit(false);
          }
        },
        onError: (_) {
          // Windows/Linux or tests do not register the native EventChannel.
        },
      );
    } catch (_) {
      // Safe fallback when ServicesBinding isn't initialized in unit tests.
    }
  }

  @override
  Future<bool> checkConnectivity() async {
    bool isReachable;
    try {
      isReachable = await _probe();
    } catch (_) {
      isReachable = false;
    }
    _emit(isReachable);
    return isReachable;
  }

  void _emit(bool online) {
    if (_disposed) return;
    if (_lastState != online) {
      _lastState = online;
      if (!_controller.isClosed) {
        _controller.add(online);
      }
    }
  }

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  @override
  void dispose() {
    _disposed = true;
    _nativeSubscription?.cancel();
    _controller.close();
  }
}

NetworkMonitor createPlatformNetworkMonitor({
  ConnectivityProbe? customProbe,
  Duration probeTimeout = const Duration(seconds: 3),
}) {
  return IoNetworkMonitor(
    customProbe: customProbe,
    probeTimeout: probeTimeout,
  );
}
