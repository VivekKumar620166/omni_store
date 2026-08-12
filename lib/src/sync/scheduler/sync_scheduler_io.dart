import 'dart:async';
import 'dart:io';

import '../../config/offline_storage_logger.dart';

import '../../network/network_monitor.dart';
import '../sync_engine.dart';
import 'sync_scheduler.dart';

/// Native Mobile (Android/iOS WorkManager hook) + Desktop (Timer/Isolate loop)
/// synchronization scheduler.
class IoSyncScheduler implements SyncScheduler {
  static const String _taskName = 'pcd_suites_periodic_outbox_sync';

  final SyncEngine _syncEngine;
  final NetworkMonitor _networkMonitor;
  final NativeBackgroundRegistrar? _backgroundRegistrar;

  StreamSubscription<bool>? _networkSub;
  Timer? _periodicTimer;
  bool _started = false;

  IoSyncScheduler({
    required SyncEngine syncEngine,
    required NetworkMonitor networkMonitor,
    NativeBackgroundRegistrar? backgroundRegistrar,
  })  : _syncEngine = syncEngine,
        _networkMonitor = networkMonitor,
        _backgroundRegistrar = backgroundRegistrar;

  bool get isRunning => _started;

  @override
  void start({Duration interval = const Duration(minutes: 15)}) {
    if (_started) return;
    _started = true;

    _networkSub = _networkMonitor.onConnectivityChanged.listen((online) {
      if (online) {
        unawaited(triggerImmediateSync());
      }
    });

    // Desktop apps stay alive cleanly on periodic Timer; Mobile also benefits
    // when app is foregrounded alongside WorkManager when closed.
    _periodicTimer = Timer.periodic(interval, (_) {
      unawaited(triggerImmediateSync());
    });

    if (Platform.isAndroid || Platform.isIOS) {
      unawaited(scheduleDeferredBackgroundSync(interval: interval));
    }
  }

  @override
  Future<void> triggerImmediateSync({String? catalogEntityType}) async {
    try {
      await _syncEngine.syncNow(catalogEntityType: catalogEntityType);
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'IoSyncScheduler trigger failed',
        error: e,
        stackTrace: stack,
      );
    }
  }

  @override
  Future<void> scheduleDeferredBackgroundSync({
    Duration interval = const Duration(minutes: 15),
  }) async {
    if (_backgroundRegistrar == null) return;
    try {
      await _backgroundRegistrar(_taskName, interval);
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'IoSyncScheduler background registration failed',
        error: e,
        stackTrace: stack,
      );
    }
  }

  @override
  void dispose() {
    _started = false;
    _networkSub?.cancel();
    _periodicTimer?.cancel();
    _networkSub = null;
    _periodicTimer = null;
  }
}

SyncScheduler createPlatformSyncScheduler({
  required SyncEngine syncEngine,
  required NetworkMonitor networkMonitor,
  NativeBackgroundRegistrar? backgroundRegistrar,
}) {
  return IoSyncScheduler(
    syncEngine: syncEngine,
    networkMonitor: networkMonitor,
    backgroundRegistrar: backgroundRegistrar,
  );
}
