import 'dart:async';
import 'dart:js_interop';

import 'network_monitor.dart';

@JS('navigator.onLine')
external bool get _navigatorOnLine;

@JS('window.addEventListener')
external void _addWindowListener(String event, JSFunction listener);

@JS('window.removeEventListener')
external void _removeWindowListener(String event, JSFunction listener);

@JS('document.addEventListener')
external void _addDocumentListener(String event, JSFunction listener);

@JS('document.removeEventListener')
external void _removeDocumentListener(String event, JSFunction listener);

@JS('document.visibilityState')
external String get _visibilityState;

/// Pure `dart:js_interop` Web network monitor (0 packages) observing
/// `navigator.onLine`, `online`, `offline`, and tab `visibilitychange`.
class WebNetworkMonitor implements NetworkMonitor {
  final ConnectivityProbe? _customProbe;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  JSFunction? _onlineHandler;
  JSFunction? _offlineHandler;
  JSFunction? _visibilityHandler;
  bool? _lastState;
  bool _disposed = false;

  WebNetworkMonitor({ConnectivityProbe? customProbe})
      : _customProbe = customProbe {
    _attachBrowserListeners();
  }

  void _attachBrowserListeners() {
    _onlineHandler = (() {
      unawaited(checkConnectivity());
    }).toJS;
    _offlineHandler = (() {
      _emit(false);
    }).toJS;
    _visibilityHandler = (() {
      if (_visibilityState == 'visible') {
        unawaited(checkConnectivity());
      }
    }).toJS;

    _addWindowListener('online', _onlineHandler!);
    _addWindowListener('offline', _offlineHandler!);
    _addDocumentListener('visibilitychange', _visibilityHandler!);
  }

  @override
  Future<bool> checkConnectivity() async {
    final online = _customProbe != null ? await _customProbe() : _navigatorOnLine;
    _emit(online);
    return online;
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
    if (_onlineHandler != null) {
      _removeWindowListener('online', _onlineHandler!);
    }
    if (_offlineHandler != null) {
      _removeWindowListener('offline', _offlineHandler!);
    }
    if (_visibilityHandler != null) {
      _removeDocumentListener('visibilitychange', _visibilityHandler!);
    }
    _controller.close();
  }
}

NetworkMonitor createPlatformNetworkMonitor({
  ConnectivityProbe? customProbe,
  Duration probeTimeout = const Duration(seconds: 3),
}) {
  return WebNetworkMonitor(customProbe: customProbe);
}

