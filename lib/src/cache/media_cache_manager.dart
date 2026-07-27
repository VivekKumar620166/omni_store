import 'package:drift/drift.dart';

import '../config/offline_storage_config.dart';
import '../database/app_database.dart';
import 'media_cache_deleter_stub.dart'
    if (dart.library.io) 'media_cache_deleter_io.dart' as disk_deleter;

typedef DiskFileDeleter = Future<void> Function(String localPath);

/// Disk media/PDF LRU cache index backed by Drift.
///
/// Tracks file byte sizes against [OfflineStorageConfig.mediaCacheMaxBytes]
/// and automatically evicts oldest unpinned entries (`lastAccessedAtMs ASC`)
/// while preserving files pinned by pending outbox uploads.
class MediaCacheManager {
  final AppDatabase _db;
  final OfflineStorageConfig _config;
  final DiskFileDeleter _deleteFile;

  MediaCacheManager({
    required AppDatabase database,
    OfflineStorageConfig config = const OfflineStorageConfig(),
    DiskFileDeleter? deleteFile,
  })  : _db = database,
        _config = config,
        _deleteFile = deleteFile ?? disk_deleter.deleteCachedDiskFile;

  Future<List<String>> recordCachedMedia({
    required String cacheKey,
    required String localPath,
    required String mimeType,
    required int sizeBytes,
    bool isPinned = false,
    int? nowMs,
  }) async {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await _db.runWriteLocked(() async {
      await _db.into(_db.mediaCacheEntries).insertOnConflictUpdate(
            MediaCacheEntriesCompanion(
              cacheKey: Value(cacheKey),
              localPath: Value(localPath),
              mimeType: Value(mimeType),
              sizeBytes: Value(sizeBytes),
              isPinned: Value(isPinned),
              lastAccessedAtMs: Value(timestamp),
              createdAtMs: Value(timestamp),
            ),
          );
    });
    return enforceBudget();
  }

  Future<void> touch(String cacheKey, {int? nowMs}) async {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await _db.runWriteLocked(() async {
      await (_db.update(_db.mediaCacheEntries)
            ..where((tbl) => tbl.cacheKey.equals(cacheKey)))
          .write(MediaCacheEntriesCompanion(lastAccessedAtMs: Value(timestamp)));
    });
  }

  Future<void> setPinned(String cacheKey, bool pinned) async {
    await _db.runWriteLocked(() async {
      await (_db.update(_db.mediaCacheEntries)
            ..where((tbl) => tbl.cacheKey.equals(cacheKey)))
          .write(MediaCacheEntriesCompanion(isPinned: Value(pinned)));
    });
  }

  Future<MediaCacheEntry?> getEntry(String cacheKey) {
    return (_db.select(_db.mediaCacheEntries)
          ..where((tbl) => tbl.cacheKey.equals(cacheKey)))
        .getSingleOrNull();
  }

  Future<int> getTotalCachedBytes() async {
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM(size_bytes), 0) AS total_bytes FROM media_cache_entries;',
        )
        .getSingle();
    return row.read<int>('total_bytes');
  }

  /// Evicts least-recently-used unpinned entries until total stored bytes fit
  /// within [maxBytes] (defaults to [OfflineStorageConfig.mediaCacheMaxBytes]).
  Future<List<String>> enforceBudget({int? maxBytes}) async {
    final limitBytes = maxBytes ?? _config.mediaCacheMaxBytes;
    var currentTotal = await getTotalCachedBytes();
    if (currentTotal <= limitBytes) return const [];

    final evictedKeys = <String>[];
    final unpinnedOrdered = await (_db.select(_db.mediaCacheEntries)
          ..where((tbl) => tbl.isPinned.equals(false))
          ..orderBy([
            (tbl) => OrderingTerm(
                  expression: tbl.lastAccessedAtMs,
                  mode: OrderingMode.asc,
                ),
          ]))
        .get();

    for (final candidate in unpinnedOrdered) {
      if (currentTotal <= limitBytes) break;
      await _deleteFile(candidate.localPath);
      await _db.runWriteLocked(() async {
        await (_db.delete(_db.mediaCacheEntries)
              ..where((tbl) => tbl.cacheKey.equals(candidate.cacheKey)))
            .go();
      });
      currentTotal -= candidate.sizeBytes;
      evictedKeys.add(candidate.cacheKey);
    }

    return evictedKeys;
  }
}
