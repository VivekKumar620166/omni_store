import '../../network/network_monitor.dart';
import '../sync_engine.dart';
import 'sync_scheduler.dart';

SyncScheduler createPlatformSyncScheduler({
  required SyncEngine syncEngine,
  required NetworkMonitor networkMonitor,
  NativeBackgroundRegistrar? backgroundRegistrar,
}) {
  return _UnsupportedSyncScheduler(syncEngine);
}

class _UnsupportedSyncScheduler implements SyncScheduler {
  final SyncEngine _engine;
  _UnsupportedSyncScheduler(this._engine);

  @override
  void start({Duration interval = const Duration(minutes: 15)}) {}

  @override
  Future<void> triggerImmediateSync({String? catalogEntityType}) async {
    await _engine.syncNow(catalogEntityType: catalogEntityType);
  }

  @override
  Future<void> scheduleDeferredBackgroundSync() async {}

  @override
  void dispose() {}
}
