import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import '../../config/offline_storage_logger.dart';

import '../../network/network_monitor.dart';
import '../sync_engine.dart';
import 'sync_scheduler.dart';

/// Pure `dart:js_interop` Web sync scheduler implementing:
/// - `navigator.locks` multi-tab leader lock (prevents duplicate outbox flushes)
/// - `BroadcastChannel` cross-tab sync completion notifications
/// - `ServiceWorker` Background Sync API (`sync-offline-actions`) registration
class WebSyncScheduler implements SyncScheduler {
  static const String _lockName = 'pcd_suites_sync_leader';
  static const String _channelName = 'pcd_suites_sync_bus';
  static const String _syncTag = 'sync-offline-actions';

  final SyncEngine _syncEngine;
  final NetworkMonitor _networkMonitor;

  StreamSubscription<bool>? _networkSub;
  Timer? _periodicTimer;
  JSObject? _broadcastChannel;
  bool _started = false;

  WebSyncScheduler({
    required SyncEngine syncEngine,
    required NetworkMonitor networkMonitor,
  })  : _syncEngine = syncEngine,
        _networkMonitor = networkMonitor;

  @override
  void start({Duration interval = const Duration(minutes: 15)}) {
    if (_started) return;
    _started = true;

    _setupBroadcastChannel();

    _networkSub = _networkMonitor.onConnectivityChanged.listen((online) {
      if (online) {
        unawaited(triggerImmediateSync());
      }
    });

    _periodicTimer = Timer.periodic(interval, (_) {
      unawaited(triggerImmediateSync());
    });
  }

  void _setupBroadcastChannel() {
    try {
      final global = globalContext;
      if (global.has('BroadcastChannel')) {
        final ctor = global.getProperty<JSFunction>('BroadcastChannel'.toJS);
        _broadcastChannel = ctor.callAsConstructor<JSObject>(_channelName.toJS);
      }
    } catch (error, stackTrace) {
      OfflineStorageLogger.global.warning(
        'BroadcastChannel unavailable; cross-tab sync notifications disabled',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _notifySiblingTabs() {
    try {
      _broadcastChannel?.callMethod('postMessage'.toJS, 'sync_completed'.toJS);
    } catch (error, stackTrace) {
      OfflineStorageLogger.global.debug(
        'Failed to notify sibling tabs of sync completion',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> triggerImmediateSync({String? catalogEntityType}) async {
    try {
      final navigator = globalContext.getProperty<JSObject?>('navigator'.toJS);
      final locks = navigator?.getProperty<JSObject?>('locks'.toJS);
      if (locks != null) {
        final completer = Completer<void>();
        final options = JSObject()..setProperty('ifAvailable'.toJS, true.toJS);
        final callback = ((JSAny? lock) {
          Future<void> run() async {
            if (lock != null) {
              await _syncEngine.syncNow(catalogEntityType: catalogEntityType);
              _notifySiblingTabs();
            }
          }

          return run().toJS;
        }).toJS;

        final promise = locks.callMethod<JSPromise<JSAny?>>(
          'request'.toJS,
          _lockName.toJS,
          options,
          callback,
        );
        promise.toDart.then((_) {
          if (!completer.isCompleted) completer.complete();
        }).catchError((Object e) {
          if (!completer.isCompleted) completer.completeError(e);
        });
        await completer.future;
        return;
      }

      await _syncEngine.syncNow(catalogEntityType: catalogEntityType);
      _notifySiblingTabs();
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'WebSyncScheduler sync failed',
        error: e,
        stackTrace: stack,
      );
    }
  }

  @override
  Future<void> scheduleDeferredBackgroundSync() async {
    try {
      final navigator = globalContext.getProperty<JSObject?>('navigator'.toJS);
      final sw = navigator?.getProperty<JSObject?>('serviceWorker'.toJS);
      final readyPromise = sw?.getProperty<JSPromise<JSObject>?>('ready'.toJS);
      if (readyPromise == null) return;

      final registration = await readyPromise.toDart;
      final syncManager = registration.getProperty<JSObject?>('sync'.toJS);
      if (syncManager != null) {
        final registerPromise = syncManager.callMethod<JSPromise<JSAny?>>(
          'register'.toJS,
          _syncTag.toJS,
        );
        await registerPromise.toDart;
      }
    } catch (error, stackTrace) {
      // Safari / Firefox fallback runs safely on tab reopen + visibilitychange.
      OfflineStorageLogger.global.debug(
        'Background Sync API unavailable; relying on tab reopen fallback',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Mirrors a pending outbox mutation into IndexedDB (`pcd_suites_web_outbox`
  /// -> `pending_requests`) so `custom_service_worker.js` can replay it on
  /// background `sync` events even after the tab is closed.
  Future<void> mirrorOutboxEntryToIndexedDb(Map<String, dynamic> entry) async {
    try {
      final global = globalContext;
      if (!global.has('indexedDB')) return;
      final idb = global.getProperty<JSObject>('indexedDB'.toJS);
      final req = idb.callMethod<JSObject>(
        'open'.toJS,
        'pcd_suites_web_outbox'.toJS,
        1.toJS,
      );
      req.setProperty(
        'onupgradeneeded'.toJS,
        ((JSObject event) {
          final target = event.getProperty<JSObject>('target'.toJS);
          final db = target.getProperty<JSObject>('result'.toJS);
          final names = db.getProperty<JSObject>('objectStoreNames'.toJS);
          final exists = names.callMethod<JSBoolean>(
            'contains'.toJS,
            'pending_requests'.toJS,
          );
          if (!exists.toDart) {
            final opts = JSObject();
            opts.setProperty('keyPath'.toJS, 'id'.toJS);
            db.callMethod('createObjectStore'.toJS, 'pending_requests'.toJS, opts);
          }
        }).toJS,
      );
      req.setProperty(
        'onsuccess'.toJS,
        ((JSObject event) {
          final target = event.getProperty<JSObject>('target'.toJS);
          final db = target.getProperty<JSObject>('result'.toJS);
          final tx = db.callMethod<JSObject>(
            'transaction'.toJS,
            'pending_requests'.toJS,
            'readwrite'.toJS,
          );
          final store = tx.callMethod<JSObject>(
            'objectStore'.toJS,
            'pending_requests'.toJS,
          );
          store.callMethod('put'.toJS, entry.jsify());
        }).toJS,
      );
    } catch (error, stackTrace) {
      // IndexedDB may be unavailable in restricted/private browsing contexts.
      OfflineStorageLogger.global.debug(
        'Unable to mirror outbox entry to IndexedDB',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  void dispose() {
    _started = false;
    _networkSub?.cancel();
    _periodicTimer?.cancel();
    try {
      _broadcastChannel?.callMethod('close'.toJS);
    } catch (error, stackTrace) {
      OfflineStorageLogger.global.debug(
        'Failed to close BroadcastChannel on dispose',
        error: error,
        stackTrace: stackTrace,
      );
    }
    _networkSub = null;
    _periodicTimer = null;
    _broadcastChannel = null;
  }
}

SyncScheduler createPlatformSyncScheduler({
  required SyncEngine syncEngine,
  required NetworkMonitor networkMonitor,
  NativeBackgroundRegistrar? backgroundRegistrar,
}) {
  return WebSyncScheduler(
    syncEngine: syncEngine,
    networkMonitor: networkMonitor,
  );
}
