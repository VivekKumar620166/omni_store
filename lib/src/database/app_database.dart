import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import '../config/offline_storage_logger.dart';

import 'connection/db_connection.dart';
import 'daos/catalog_dao.dart';
import 'daos/outbox_dao.dart';
import 'daos/settings_dao.dart';
import 'tables/app_settings_table.dart';
import 'tables/media_cache_table.dart';
import 'tables/pending_outbox_table.dart';
import 'tables/sync_catalog_table.dart';

part 'app_database.g.dart';

/// Unified cross-platform Drift database (Mobile, Desktop, Web WASM).
///
/// Hosts key-value settings + TTL, offline catalog + FTS5 search,
/// transactional outbox queue, and media LRU metadata under one WAL engine.
@DriftDatabase(
  tables: [
    AppSettingsEntries,
    PendingOutboxEntries,
    MediaCacheEntries,
    SyncCatalogEntries,
  ],
  daos: [SettingsDao, OutboxDao, CatalogDao],
)
class AppDatabase extends _$AppDatabase {
  final DbOpenMetadata? Function()? _metadataGetter;
  DbOpenMetadata _openMetadata;
  Completer<void>? _writeLock;

  AppDatabase._(super.executor, {DbOpenMetadata? Function()? metadataGetter})
    : _metadataGetter = metadataGetter,
      _openMetadata = const DbOpenMetadata(platformStorageMode: 'initializing');

  /// Opens the persistent platform database across Android, iOS, macOS,
  /// Windows, Linux, and Web.
  factory AppDatabase({
    String name = 'pcd_suites_offline',
    bool shareAcrossIsolates = true,
    Future<Uint8List?> Function()? initializeSeedBytes,
  }) {
    DbOpenMetadata? captured;
    final executor = openPlatformDatabase(
      name: name,
      shareAcrossIsolates: shareAcrossIsolates,
      initializeSeedBytes: initializeSeedBytes,
      onOpened: (meta) => captured = meta,
    );
    return AppDatabase._(executor, metadataGetter: () => captured);
  }

  /// Opens an isolated SQLite `:memory:` database for tests.
  factory AppDatabase.inMemory() {
    return AppDatabase._(openInMemoryDatabase())
      .._openMetadata = const DbOpenMetadata(platformStorageMode: 'in_memory');
  }

  /// Custom executor constructor for specialized tests (e.g. migration checks).
  AppDatabase.forExecutor(super.executor)
    : _metadataGetter = null,
      _openMetadata = const DbOpenMetadata(platformStorageMode: 'custom') {
    _openMetadata = const DbOpenMetadata(platformStorageMode: 'custom');
  }

  DbOpenMetadata get openMetadata => _metadataGetter?.call() ?? _openMetadata;

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createSecondaryObjects();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 1 || to > schemaVersion) {
        throw StateError(
          'Unsupported database schema migration: $from -> $to.',
        );
      }
      for (var version = from + 1; version <= to; version++) {
        if (version == 2) {
          await _createSecondaryObjects();
        } else {
          throw StateError(
            'No database migration is defined for schema version $version.',
          );
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
      if (!kIsWeb) {
        await customStatement('PRAGMA journal_mode = WAL;');
        await customStatement('PRAGMA synchronous = NORMAL;');
      }
    },
  );

  Future<void> _createSecondaryObjects() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_catalog_filter '
      'ON sync_catalog_entries (entity_type, is_deleted, division, updated_at_ms DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_outbox_priority '
      'ON pending_outbox_entries (status, priority, created_at_ms);',
    );
    await customStatement(
      'CREATE VIRTUAL TABLE IF NOT EXISTS catalog_fts '
      'USING fts5(entity_type UNINDEXED, record_id UNINDEXED, title, subtitle, division, category);',
    );
  }

  /// Serializes write sequences across async callers to eliminate race failures.
  Future<T> runWriteLocked<T>(Future<T> Function() action) async {
    while (_writeLock != null) {
      await _writeLock!.future;
    }
    final lock = Completer<void>();
    _writeLock = lock;
    try {
      return await action();
    } finally {
      _writeLock = null;
      if (!lock.isCompleted) {
        lock.complete();
      }
    }
  }

  /// Runs [action] inside an ACID database transaction guarded by the write lock.
  Future<T> runAtomicTransaction<T>(Future<T> Function() action) {
    return runWriteLocked(() => transaction(action));
  }

  /// Runs SQLite `PRAGMA integrity_check` and returns `true` only when `ok`.
  Future<bool> checkIntegrity() async {
    try {
      final rows = await customSelect('PRAGMA integrity_check;').get();
      if (rows.isEmpty) return false;
      final value = rows.first.data.values.first?.toString().toLowerCase();
      return value == 'ok';
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'SQLite integrity check failed to execute',
        error: e,
        stackTrace: stack,
      );
      return false;
    }
  }

  /// Releases freeable SQLite page cache memory during OS low-memory pressure.
  Future<void> shrinkMemory() async {
    try {
      await customStatement('PRAGMA shrink_memory;');
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'SQLite memory shrink failed',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Compacts database free pages on disk after bulk deletions.
  Future<void> vacuumStorage() async {
    await runWriteLocked(() async {
      await customStatement('VACUUM;');
    });
  }

  /// Removes all user-scoped domain rows and outbox mutations on logout or
  /// account switch, preserving global non-sensitive app preferences.
  Future<void> clearUserSessionData(String userId) async {
    await runAtomicTransaction(() async {
      await (delete(
        pendingOutboxEntries,
      )..where((tbl) => tbl.userId.equals(userId))).go();
      await (delete(
        syncCatalogEntries,
      )..where((tbl) => tbl.userId.equals(userId))).go();
      await customStatement(
        'DELETE FROM catalog_fts WHERE NOT EXISTS ('
        'SELECT 1 FROM sync_catalog_entries s '
        'WHERE s.entity_type = catalog_fts.entity_type '
        'AND s.id = catalog_fts.record_id);',
      );
    });
  }
}
