import 'dart:convert';

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_settings_table.dart';

part 'settings_dao.g.dart';

/// Manages namespaced key-value preferences and TTL cache records inside Drift.
@DriftAccessor(tables: [AppSettingsEntries])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Future<void> setRawValue({
    required String namespace,
    required String key,
    required Object? value,
    required String valueType,
    Duration? ttl,
    int? nowMs,
  }) async {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final expiresAt = ttl != null ? timestamp + ttl.inMilliseconds : null;
    final encoded = jsonEncode(value);

    await db.runWriteLocked(() async {
      await into(appSettingsEntries).insertOnConflictUpdate(
        AppSettingsEntriesCompanion(
          namespace: Value(namespace),
          storageKey: Value(key),
          valueJson: Value(encoded),
          valueType: Value(valueType),
          expiresAtMs: Value(expiresAt),
          updatedAtMs: Value(timestamp),
        ),
      );
    });
  }

  Future<AppSettingsEntry?> getRawEntry({
    required String namespace,
    required String key,
    int? nowMs,
  }) async {
    final entry = await (select(appSettingsEntries)
          ..where(
            (tbl) =>
                tbl.namespace.equals(namespace) & tbl.storageKey.equals(key),
          ))
        .getSingleOrNull();

    if (entry == null) return null;

    final currentMs = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    if (entry.expiresAtMs != null && currentMs > entry.expiresAtMs!) {
      await deleteKey(namespace: namespace, key: key);
      return null;
    }
    return entry;
  }

  Future<void> deleteKey({
    required String namespace,
    required String key,
  }) async {
    await db.runWriteLocked(() async {
      await (delete(appSettingsEntries)
            ..where(
              (tbl) =>
                  tbl.namespace.equals(namespace) & tbl.storageKey.equals(key),
            ))
          .go();
    });
  }

  Future<bool> containsKey({
    required String namespace,
    required String key,
    int? nowMs,
  }) async {
    final entry = await getRawEntry(namespace: namespace, key: key, nowMs: nowMs);
    return entry != null;
  }

  Future<void> clearNamespace(String namespace) async {
    await db.runWriteLocked(() async {
      await (delete(appSettingsEntries)
            ..where((tbl) => tbl.namespace.equals(namespace)))
          .go();
    });
  }

  Future<int> countInNamespace(String namespace) async {
    final countExp = appSettingsEntries.storageKey.count();
    final query = selectOnly(appSettingsEntries)
      ..addColumns([countExp])
      ..where(appSettingsEntries.namespace.equals(namespace));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<List<String>> keysInNamespace(String namespace) async {
    final rows = await (select(appSettingsEntries)
          ..where((tbl) => tbl.namespace.equals(namespace)))
        .get();
    return rows.map((row) => row.storageKey).toList(growable: false);
  }

  Future<int> pruneExpired({int? nowMs}) async {
    final currentMs = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return db.runWriteLocked(() async {
      return (delete(appSettingsEntries)
            ..where(
              (tbl) =>
                  tbl.expiresAtMs.isNotNull() &
                  tbl.expiresAtMs.isSmallerThanValue(currentMs),
            ))
          .go();
    });
  }

  Future<int> pruneOlderThan(int cutoffEpochMs) async {
    return db.runWriteLocked(() async {
      return (delete(appSettingsEntries)
            ..where((tbl) => tbl.updatedAtMs.isSmallerThanValue(cutoffEpochMs)))
          .go();
    });
  }

  /// Reactively watches a single setting key (Hive `box.watch(key: ...)` parity).
  Stream<T?> watchValue<T>({
    required String namespace,
    required String key,
  }) {
    final query = select(appSettingsEntries)
      ..where(
        (tbl) => tbl.namespace.equals(namespace) & tbl.storageKey.equals(key),
      );
    return query.watchSingleOrNull().map((row) {
      if (row == null) return null;
      if (row.expiresAtMs != null &&
          row.expiresAtMs! < DateTime.now().millisecondsSinceEpoch) {
        return null;
      }
      final decoded = jsonDecode(row.valueJson);
      if (decoded is T) return decoded;
      return null;
    });
  }
}
