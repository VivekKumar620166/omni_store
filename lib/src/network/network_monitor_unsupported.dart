import 'dart:async';

import 'network_monitor.dart';

NetworkMonitor createPlatformNetworkMonitor({
  ConnectivityProbe? customProbe,
  Duration probeTimeout = const Duration(seconds: 3),
}) {
  return _UnsupportedNetworkMonitor();
}

class _UnsupportedNetworkMonitor implements NetworkMonitor {
  final _controller = StreamController<bool>.broadcast();

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  @override
  Future<bool> checkConnectivity() async => false;

  @override
  void dispose() {
    _controller.close();
  }
}

