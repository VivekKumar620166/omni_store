import '../../network/network_monitor.dart';
import '../sync_engine.dart';
import 'sync_scheduler_unsupported.dart'
    if (dart.library.js_interop) 'sync_scheduler_web.dart'
    if (dart.library.io) 'sync_scheduler_io.dart' as impl;

/// Coordinates automatic offline sync across Mobile, Desktop, and Web
/// using platform-appropriate background & leader-election primitives.
abstract class SyncScheduler {
  void start({Duration interval = const Duration(minutes: 15)});
  Future<void> triggerImmediateSync({String? catalogEntityType});
  Future<void> scheduleDeferredBackgroundSync();
  void dispose();
}

typedef NativeBackgroundRegistrar = Future<void> Function(
  String uniqueTaskName,
  Duration frequency,
);

SyncScheduler createPlatformSyncScheduler({
  required SyncEngine syncEngine,
  required NetworkMonitor networkMonitor,
  NativeBackgroundRegistrar? backgroundRegistrar,
}) {
  return impl.createPlatformSyncScheduler(
    syncEngine: syncEngine,
    networkMonitor: networkMonitor,
    backgroundRegistrar: backgroundRegistrar,
  );
}
