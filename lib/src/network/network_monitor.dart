import 'network_monitor_unsupported.dart'
    if (dart.library.js_interop) 'network_monitor_web.dart'
    if (dart.library.io) 'network_monitor_io.dart' as impl;

/// Zero-package cross-platform network & real-internet reachability monitor.
///
/// Combines native OS callbacks (`NetworkCallback` Android, `NWPathMonitor`
/// iOS/macOS, Web `navigator.onLine` + `visibilitychange` + `online/offline`)
/// with active reachability probing so captive portals never fool sync logic.
abstract class NetworkMonitor {
  /// Stream emitting `true` when internet is reachable and `false` otherwise.
  Stream<bool> get onConnectivityChanged;

  /// Current last-known or freshly probed connectivity state.
  Future<bool> checkConnectivity();

  /// Releases native channels, timers, and browser event listeners.
  void dispose();
}

typedef ConnectivityProbe = Future<bool> Function();

NetworkMonitor createPlatformNetworkMonitor({
  ConnectivityProbe? customProbe,
  Duration probeTimeout = const Duration(seconds: 3),
}) {
  return impl.createPlatformNetworkMonitor(
    customProbe: customProbe,
    probeTimeout: probeTimeout,
  );
}

