import 'package:drift/drift.dart';

/// Outbox statuses for deterministic crash recovery and Dead-Letter handling.
abstract final class OutboxStatus {
  static const String pending = 'PENDING';
  static const String inFlight = 'IN_FLIGHT';
  static const String failedDlq = 'FAILED_DLQ';
}

/// Priority levels controlling flush order (`HIGH` orders/visits upload first).
abstract final class OutboxPriority {
  static const int high = 0;
  static const int medium = 1;
  static const int low = 2;
}

/// Transactional Outbox queue storing offline user mutations independently
/// from server-synced tables so server refreshes never overwrite offline work.
class PendingOutboxEntries extends Table {
  /// Client-generated RFC 4122 UUID v4 used as `X-Idempotency-Key`.
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get entityType => text()();
  TextColumn get operation => text()();
  IntColumn get priority => integer().withDefault(const Constant(1))();
  IntColumn get payloadVersion => integer().withDefault(const Constant(1))();
  TextColumn get payloadJson => text()();
  TextColumn get localFilePathsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get status =>
      text().withDefault(const Constant(OutboxStatus.pending))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
