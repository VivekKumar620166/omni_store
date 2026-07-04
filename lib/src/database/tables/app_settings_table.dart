import 'package:drift/drift.dart';

/// Stores namespaced key-value application settings and TTL cache payloads.
///
/// Replaces Hive boxes and SharedPreferences so everything lives in one engine.
class AppSettingsEntries extends Table {
  TextColumn get namespace => text()();
  TextColumn get storageKey => text()();
  TextColumn get valueJson => text()();
  TextColumn get valueType => text()();
  IntColumn get expiresAtMs => integer().nullable()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {namespace, storageKey};
}
