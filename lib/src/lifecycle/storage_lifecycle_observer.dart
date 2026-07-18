import 'dart:async';

import 'package:flutter/widgets.dart';
import '../config/offline_storage_logger.dart';

import '../database/app_database.dart';

/// Observes Flutter lifecycle events to trigger resume-time sync checks and
/// release SQLite/in-memory cache allocations under OS low-memory pressure.
class StorageLifecycleObserver with WidgetsBindingObserver {
  final AppDatabase _database;
  final Future<void> Function()? _onAppResumed;
  final VoidCallback? _onTrimMemoryCache;
  bool _isAttached = false;

  StorageLifecycleObserver({
    required AppDatabase database,
    Future<void> Function()? onAppResumed,
    VoidCallback? onTrimMemoryCache,
  }) : _database = database,
       _onAppResumed = onAppResumed,
       _onTrimMemoryCache = onTrimMemoryCache;

  bool get isAttached => _isAttached;

  void attach() {
    if (_isAttached) return;
    WidgetsBinding.instance.addObserver(this);
    _isAttached = true;
  }

  void dispose() {
    if (!_isAttached) return;
    WidgetsBinding.instance.removeObserver(this);
    _isAttached = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(handleAppResumed());
    }
  }

  @override
  void didHaveMemoryPressure() {
    unawaited(handleMemoryPressure());
  }

  /// Exposed for deterministic unit verification in Gate G2 tests.
  Future<void> handleAppResumed() async {
    try {
      await _onAppResumed?.call();
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'StorageLifecycleObserver resume hook error',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Clears in-memory KV caches and invokes SQLite `PRAGMA shrink_memory`.
  Future<void> handleMemoryPressure() async {
    try {
      _onTrimMemoryCache?.call();
      await _database.shrinkMemory();
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'StorageLifecycleObserver memory pressure error',
        error: e,
        stackTrace: stack,
      );
    }
  }
}
