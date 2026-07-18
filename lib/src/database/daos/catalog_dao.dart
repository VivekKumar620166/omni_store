import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_catalog_table.dart';

part 'catalog_dao.g.dart';

/// Metrics describing a single app-level server-to-local sync batch.
class CatalogSyncBatchReport {
  final int upsertedCount;
  final int skippedUnchangedCount;
  final int skippedDirtyCount;
  final int deletedCount;

  const CatalogSyncBatchReport({
    required this.upsertedCount,
    required this.skippedUnchangedCount,
    required this.skippedDirtyCount,
    required this.deletedCount,
  });
}

/// Manages paginated local catalog queries, FTS5 search, SHA-256 skip diffing,
/// `syncBatchId` delete cleanup, and dirty-row protection.
@DriftAccessor(tables: [SyncCatalogEntries])
class CatalogDao extends DatabaseAccessor<AppDatabase> with _$CatalogDaoMixin {
  CatalogDao(super.db);

  /// Queries a single page (`LIMIT`/`OFFSET`) without loading full table into RAM.
  Future<List<SyncCatalogEntry>> queryPaged({
    required String entityType,
    String? division,
    int limit = 20,
    int offset = 0,
  }) {
    final query = _buildPagedQuery(
      entityType: entityType,
      division: division,
      limit: limit,
      offset: offset,
    );
    return query.get();
  }

  /// Reactive stream emitting updated slices whenever matching rows change.
  Stream<List<SyncCatalogEntry>> watchPaged({
    required String entityType,
    String? division,
    int limit = 20,
    int offset = 0,
  }) {
    final query = _buildPagedQuery(
      entityType: entityType,
      division: division,
      limit: limit,
      offset: offset,
    );
    return query.watch();
  }

  SimpleSelectStatement<$SyncCatalogEntriesTable, SyncCatalogEntry>
      _buildPagedQuery({
    required String entityType,
    String? division,
    required int limit,
    required int offset,
  }) {
    final query = select(syncCatalogEntries)
      ..where((tbl) {
        var predicate =
            tbl.entityType.equals(entityType) & tbl.isDeleted.equals(false);
        if (division != null && division.isNotEmpty) {
          predicate = predicate & tbl.division.equals(division);
        }
        return predicate;
      })
      ..orderBy([
        (tbl) => OrderingTerm(expression: tbl.title, mode: OrderingMode.asc),
      ])
      ..limit(limit, offset: offset);
    return query;
  }

  /// Instant SQLite FTS5 prefix/full-text search (`< 2ms` across large catalogs).
  Future<List<SyncCatalogEntry>> searchFts({
    required String entityType,
    required String query,
    int limit = 20,
    int offset = 0,
  }) async {
    final sanitized = _toFtsPrefixQuery(query);
    if (sanitized.isEmpty) {
      return queryPaged(entityType: entityType, limit: limit, offset: offset);
    }

    final rows = await customSelect(
      'SELECT s.* FROM sync_catalog_entries s '
      'INNER JOIN catalog_fts f ON f.entity_type = s.entity_type AND f.record_id = s.id '
      'WHERE s.entity_type = ? AND s.is_deleted = 0 AND catalog_fts MATCH ? '
      'ORDER BY bm25(catalog_fts) LIMIT ? OFFSET ?;',
      variables: [
        Variable.withString(entityType),
        Variable.withString(sanitized),
        Variable.withInt(limit),
        Variable.withInt(offset),
      ],
      readsFrom: {syncCatalogEntries},
    ).get();

    return rows.map((row) => syncCatalogEntries.map(row.data)).toList();
  }

  String _toFtsPrefixQuery(String raw) {
    final tokens = raw
        .trim()
        .split(RegExp(r'\s+'))
        .map((t) => t.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), ''))
        .where((t) => t.isNotEmpty)
        .map((t) => '$t*')
        .toList();
    return tokens.join(' ');
  }

  /// Performs app-level reconciliation against a server list without backend
  /// sync endpoints:
  /// - Preserves un-synced dirty local rows (`isSynced == false`).
  /// - Skips disk writes when `checksum` matches unchanged rows.
  /// - Tags seen IDs with [syncBatchId] and removes missing rows without
  ///   hitting SQLite `IN (...)` parameter limits on 10,000+ rows.
  Future<CatalogSyncBatchReport> syncServerSnapshot({
    required String entityType,
    required String syncBatchId,
    required List<SyncCatalogEntriesCompanion> incomingRows,
    int chunkSize = 500,
  }) async {
    return db.runAtomicTransaction(() async {
      final existingRows = await (select(syncCatalogEntries)
            ..where((tbl) => tbl.entityType.equals(entityType)))
          .get();

      final existingById = {for (final row in existingRows) row.id: row};
      final dirtyIds = <String>{};
      final checksumMatchBatchIds = <String>[];
      final toUpsert = <SyncCatalogEntriesCompanion>[];

      var skippedUnchanged = 0;
      var skippedDirty = 0;

      for (final incoming in incomingRows) {
        final id = incoming.id.value;
        final existing = existingById[id];

        if (existing != null && !existing.isSynced) {
          dirtyIds.add(id);
          skippedDirty++;
          continue;
        }

        if (existing != null && existing.checksum == incoming.checksum.value) {
          skippedUnchanged++;
          checksumMatchBatchIds.add(id);
          continue;
        }

        toUpsert.add(
          incoming.copyWith(
            syncBatchId: Value(syncBatchId),
            isSynced: const Value(true),
            isDeleted: const Value(false),
          ),
        );
      }

      if (toUpsert.isNotEmpty) {
        await batch((b) {
          b.insertAllOnConflictUpdate(syncCatalogEntries, toUpsert);
        });
        await _upsertFtsEntries(toUpsert);
      }

      // Mark unchanged items with current syncBatchId without touching payload/UI watch unnecessarily.
      for (var i = 0; i < checksumMatchBatchIds.length; i += chunkSize) {
        final slice = checksumMatchBatchIds.sublist(
          i,
          (i + chunkSize > checksumMatchBatchIds.length)
              ? checksumMatchBatchIds.length
              : i + chunkSize,
        );
        await customStatement(
          'UPDATE sync_catalog_entries SET sync_batch_id = ? '
          'WHERE entity_type = ? AND id IN (${List.filled(slice.length, '?').join(',')});',
          [syncBatchId, entityType, ...slice],
        );
      }

      final deletedCount = await (delete(syncCatalogEntries)
            ..where(
              (tbl) =>
                  tbl.entityType.equals(entityType) &
                  tbl.syncBatchId.isNotValue(syncBatchId) &
                  tbl.isSynced.equals(true),
            ))
          .go();

      if (deletedCount > 0) {
        await customStatement(
          'DELETE FROM catalog_fts WHERE entity_type = ? AND NOT EXISTS ('
          'SELECT 1 FROM sync_catalog_entries s '
          'WHERE s.entity_type = catalog_fts.entity_type AND s.id = catalog_fts.record_id);',
          [entityType],
        );
      }

      return CatalogSyncBatchReport(
        upsertedCount: toUpsert.length,
        skippedUnchangedCount: skippedUnchanged,
        skippedDirtyCount: skippedDirty,
        deletedCount: deletedCount,
      );
    });
  }

  /// Inserts or updates a local un-synced edit (`isSynced = false`).
  Future<void> saveLocalDirty(SyncCatalogEntriesCompanion entry) async {
    final dirty = entry.copyWith(isSynced: const Value(false));
    await db.runAtomicTransaction(() async {
      await into(syncCatalogEntries).insertOnConflictUpdate(dirty);
      await _upsertFtsEntries([dirty]);
    });
  }

  /// Soft-deletes a local row while keeping it tracked until synced.
  Future<void> softDeleteLocal({
    required String entityType,
    required String id,
    int? nowMs,
  }) async {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await db.runAtomicTransaction(() async {
      await (update(syncCatalogEntries)
            ..where(
              (tbl) => tbl.entityType.equals(entityType) & tbl.id.equals(id),
            ))
          .write(
        SyncCatalogEntriesCompanion(
          isDeleted: const Value(true),
          isSynced: const Value(false),
          updatedAtMs: Value(timestamp),
        ),
      );
      await customStatement(
        'DELETE FROM catalog_fts WHERE entity_type = ? AND record_id = ?;',
        [entityType, id],
      );
    });
  }

  Future<int> countEntities(String entityType) async {
    final countExp = syncCatalogEntries.id.count();
    final query = selectOnly(syncCatalogEntries)
      ..addColumns([countExp])
      ..where(
        syncCatalogEntries.entityType.equals(entityType) &
            syncCatalogEntries.isDeleted.equals(false),
      );
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<void> _upsertFtsEntries(
    List<SyncCatalogEntriesCompanion> entries,
  ) async {
    for (final entry in entries) {
      final entityType = entry.entityType.value;
      final id = entry.id.value;
      await customStatement(
        'DELETE FROM catalog_fts WHERE entity_type = ? AND record_id = ?;',
        [entityType, id],
      );
      if (entry.isDeleted.present && entry.isDeleted.value) {
        continue;
      }
      await customStatement(
        'INSERT INTO catalog_fts(entity_type, record_id, title, subtitle, division, category) '
        'VALUES (?, ?, ?, ?, ?, ?);',
        [
          entityType,
          id,
          entry.title.value,
          entry.subtitle.present ? entry.subtitle.value : '',
          entry.division.present ? entry.division.value : '',
          entry.category.present ? entry.category.value : '',
        ],
      );
    }
  }
}
