import 'package:drift/drift.dart';

/// Unified offline catalog / domain sync table supporting low-RAM pagination,
/// SHA-256 skip diffing, syncBatchId delete sweeps, and dirty-row protection.
class SyncCatalogEntries extends Table {
  TextColumn get entityType => text()();
  TextColumn get id => text()();
  TextColumn get userId => text().withDefault(const Constant(''))();
  TextColumn get title => text()();
  TextColumn get subtitle => text().withDefault(const Constant(''))();
  TextColumn get division => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant(''))();
  RealColumn get price => real().nullable()();
  IntColumn get stockQty => integer().nullable()();
  IntColumn get expiryEpochMs => integer().nullable()();
  TextColumn get payloadJson => text()();
  TextColumn get checksum => text()();
  TextColumn get syncBatchId => text()();
  IntColumn get updatedAtMs => integer()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(true))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {entityType, id};
}
