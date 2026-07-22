import '../database/app_database.dart';

/// Snapshot of local storage health, table counts, outbox backlog, and size.
class StorageDiagnosticReport {
  final bool integrityOk;
  final String platformStorageMode;
  final List<String> missingBrowserFeatures;
  final int estimatedDbBytes;
  final int settingsCount;
  final int pendingOutboxCount;
  final int dlqOutboxCount;
  final int catalogCount;
  final int mediaCacheCount;
  final int mediaCacheBytes;

  const StorageDiagnosticReport({
    required this.integrityOk,
    required this.platformStorageMode,
    required this.missingBrowserFeatures,
    required this.estimatedDbBytes,
    required this.settingsCount,
    required this.pendingOutboxCount,
    required this.dlqOutboxCount,
    required this.catalogCount,
    required this.mediaCacheCount,
    required this.mediaCacheBytes,
  });

  Map<String, dynamic> toJson() => {
        'integrityOk': integrityOk,
        'platformStorageMode': platformStorageMode,
        'missingBrowserFeatures': missingBrowserFeatures,
        'estimatedDbBytes': estimatedDbBytes,
        'settingsCount': settingsCount,
        'pendingOutboxCount': pendingOutboxCount,
        'dlqOutboxCount': dlqOutboxCount,
        'catalogCount': catalogCount,
        'mediaCacheCount': mediaCacheCount,
        'mediaCacheBytes': mediaCacheBytes,
      };
}

/// Collects live diagnostics across Mobile, Desktop, and Web using SQLite
/// PRAGMAs (`page_count * page_size`) without direct filesystem imports.
class StorageDiagnostics {
  final AppDatabase _db;

  const StorageDiagnostics(this._db);

  Future<StorageDiagnosticReport> collectReport({String? catalogEntityType}) async {
    final integrityOk = await _db.checkIntegrity();
    final estimatedBytes = await _readEstimatedDbBytes();

    final settingsCount = await _countRows('app_settings_entries');
    final pendingCount = await _countRows(
      'pending_outbox_entries',
      whereClause: "status != 'FAILED_DLQ'",
    );
    final dlqCount = await _countRows(
      'pending_outbox_entries',
      whereClause: "status = 'FAILED_DLQ'",
    );
    final catalogCount = catalogEntityType == null
        ? await _countRows('sync_catalog_entries', whereClause: 'is_deleted = 0')
        : await _db.catalogDao.countEntities(catalogEntityType);

    final mediaStats = await _db.customSelect(
      'SELECT COUNT(*) AS cnt, COALESCE(SUM(size_bytes), 0) AS total_bytes '
      'FROM media_cache_entries;',
    ).getSingle();

    final metadata = _db.openMetadata;
    return StorageDiagnosticReport(
      integrityOk: integrityOk,
      platformStorageMode: metadata.platformStorageMode,
      missingBrowserFeatures: metadata.missingBrowserFeatures,
      estimatedDbBytes: estimatedBytes,
      settingsCount: settingsCount,
      pendingOutboxCount: pendingCount,
      dlqOutboxCount: dlqCount,
      catalogCount: catalogCount,
      mediaCacheCount: mediaStats.read<int>('cnt'),
      mediaCacheBytes: mediaStats.read<int>('total_bytes'),
    );
  }

  Future<int> _readEstimatedDbBytes() async {
    try {
      final pageCountRow = await _db.customSelect('PRAGMA page_count;').getSingle();
      final pageSizeRow = await _db.customSelect('PRAGMA page_size;').getSingle();
      final pageCount = (pageCountRow.data.values.first as num?)?.toInt() ?? 0;
      final pageSize = (pageSizeRow.data.values.first as num?)?.toInt() ?? 0;
      return pageCount * pageSize;
    } catch (_) {
      return 0;
    }
  }

  Future<int> _countRows(String tableName, {String? whereClause}) async {
    final sql = whereClause == null
        ? 'SELECT COUNT(*) AS cnt FROM $tableName;'
        : 'SELECT COUNT(*) AS cnt FROM $tableName WHERE $whereClause;';
    final row = await _db.customSelect(
      sql,
      readsFrom: {
        _db.appSettingsEntries,
        _db.pendingOutboxEntries,
        _db.syncCatalogEntries,
      },
    ).getSingle();
    return row.read<int>('cnt');
  }
}
