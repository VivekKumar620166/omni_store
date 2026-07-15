import 'package:drift/drift.dart';

import '../../security/uuid_generator.dart';
import '../app_database.dart';
import '../tables/pending_outbox_table.dart';

part 'outbox_dao.g.dart';

/// Transactional outbox access object supporting priority queues, `IN_FLIGHT`
/// crash recovery, attachment path updates, and Dead-Letter Queue isolation.
@DriftAccessor(tables: [PendingOutboxEntries])
class OutboxDao extends DatabaseAccessor<AppDatabase> with _$OutboxDaoMixin {
  OutboxDao(super.db);

  Future<String> enqueue({
    required String userId,
    required String entityType,
    required String operation,
    required String payloadJson,
    int priority = OutboxPriority.medium,
    int payloadVersion = 1,
    String localFilePathsJson = '[]',
    String? idempotencyKey,
    int? nowMs,
  }) async {
    final id = idempotencyKey ?? UuidGenerator.v4();
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;

    await db.runWriteLocked(() async {
      await into(pendingOutboxEntries).insert(
        PendingOutboxEntriesCompanion(
          id: Value(id),
          userId: Value(userId),
          entityType: Value(entityType),
          operation: Value(operation),
          priority: Value(priority),
          payloadVersion: Value(payloadVersion),
          payloadJson: Value(payloadJson),
          localFilePathsJson: Value(localFilePathsJson),
          status: const Value(OutboxStatus.pending),
          retryCount: const Value(0),
          createdAtMs: Value(timestamp),
          updatedAtMs: Value(timestamp),
        ),
      );
    });
    return id;
  }

  /// Fetches pending mutations ordered by highest priority then FIFO order.
  Future<List<PendingOutboxEntry>> getPendingBatch({
    int limit = 20,
    String? userId,
  }) async {
    final query = select(pendingOutboxEntries)
      ..where((tbl) {
        final isPending = tbl.status.equals(OutboxStatus.pending);
        if (userId != null && userId.isNotEmpty) {
          return isPending & tbl.userId.equals(userId);
        }
        return isPending;
      })
      ..orderBy([
        (tbl) => OrderingTerm(expression: tbl.priority, mode: OrderingMode.asc),
        (tbl) =>
            OrderingTerm(expression: tbl.createdAtMs, mode: OrderingMode.asc),
      ])
      ..limit(limit);
    return query.get();
  }

  Future<void> markInFlight(String id, {int? nowMs}) async {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await db.runWriteLocked(() async {
      await (update(pendingOutboxEntries)..where((tbl) => tbl.id.equals(id)))
          .write(
        PendingOutboxEntriesCompanion(
          status: const Value(OutboxStatus.inFlight),
          updatedAtMs: Value(timestamp),
        ),
      );
    });
  }

  /// Recovers mutations left `IN_FLIGHT` when the app crashed or was killed mid-sync.
  Future<int> resetStaleInFlight(Duration staleAfter, {int? nowMs}) async {
    final currentMs = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final cutoffMs = currentMs - staleAfter.inMilliseconds;
    return db.runWriteLocked(() async {
      return (update(pendingOutboxEntries)
            ..where(
              (tbl) =>
                  tbl.status.equals(OutboxStatus.inFlight) &
                  tbl.updatedAtMs.isSmallerOrEqualValue(cutoffMs),
            ))
          .write(
        PendingOutboxEntriesCompanion(
          status: const Value(OutboxStatus.pending),
          updatedAtMs: Value(currentMs),
        ),
      );
    });
  }

  Future<void> updatePayloadAndAttachments({
    required String id,
    required String payloadJson,
    required String localFilePathsJson,
    int? nowMs,
  }) async {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await db.runWriteLocked(() async {
      await (update(pendingOutboxEntries)..where((tbl) => tbl.id.equals(id)))
          .write(
        PendingOutboxEntriesCompanion(
          payloadJson: Value(payloadJson),
          localFilePathsJson: Value(localFilePathsJson),
          updatedAtMs: Value(timestamp),
        ),
      );
    });
  }

  /// Pauses an `IN_FLIGHT` item back to `PENDING` without incrementing retries
  /// (used when auth session expires `401` and requires user re-login).
  Future<void> pauseInFlightAsPending(String id, {String? reason, int? nowMs}) async {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await db.runWriteLocked(() async {
      await (update(pendingOutboxEntries)..where((tbl) => tbl.id.equals(id)))
          .write(
        PendingOutboxEntriesCompanion(
          status: const Value(OutboxStatus.pending),
          lastError: Value(reason),
          updatedAtMs: Value(timestamp),
        ),
      );
    });
  }

  Future<void> markCompleted(String id) async {
    await db.runWriteLocked(() async {
      await (delete(pendingOutboxEntries)..where((tbl) => tbl.id.equals(id)))
          .go();
    });
  }

  /// Increments retry count or moves entry to `FAILED_DLQ` once [maxRetries]
  /// is reached so broken items never drain battery in endless loops.
  Future<String> markRetryOrDlq({
    required String id,
    required String error,
    required int maxRetries,
    int? nowMs,
  }) async {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return db.runWriteLocked(() async {
      final entry = await (select(pendingOutboxEntries)
            ..where((tbl) => tbl.id.equals(id)))
          .getSingleOrNull();
      if (entry == null) return OutboxStatus.failedDlq;

      final nextRetries = entry.retryCount + 1;
      final nextStatus = nextRetries >= maxRetries
          ? OutboxStatus.failedDlq
          : OutboxStatus.pending;

      await (update(pendingOutboxEntries)..where((tbl) => tbl.id.equals(id)))
          .write(
        PendingOutboxEntriesCompanion(
          status: Value(nextStatus),
          retryCount: Value(nextRetries),
          lastError: Value(error),
          updatedAtMs: Value(timestamp),
        ),
      );
      return nextStatus;
    });
  }

  Future<List<PendingOutboxEntry>> getDlqEntries({String? userId}) {
    final query = select(pendingOutboxEntries)
      ..where((tbl) {
        final isDlq = tbl.status.equals(OutboxStatus.failedDlq);
        if (userId != null && userId.isNotEmpty) {
          return isDlq & tbl.userId.equals(userId);
        }
        return isDlq;
      })
      ..orderBy([
        (tbl) =>
            OrderingTerm(expression: tbl.updatedAtMs, mode: OrderingMode.desc),
      ]);
    return query.get();
  }

  Future<void> requeueFromDlq(String id, {int? nowMs}) async {
    final timestamp = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    await db.runWriteLocked(() async {
      await (update(pendingOutboxEntries)..where((tbl) => tbl.id.equals(id)))
          .write(
        PendingOutboxEntriesCompanion(
          status: const Value(OutboxStatus.pending),
          retryCount: const Value(0),
          lastError: const Value(null),
          updatedAtMs: Value(timestamp),
        ),
      );
    });
  }

  Stream<int> watchPendingCount({String? userId}) {
    final countExp = pendingOutboxEntries.id.count();
    final query = selectOnly(pendingOutboxEntries)..addColumns([countExp]);
    if (userId != null && userId.isNotEmpty) {
      query.where(
        pendingOutboxEntries.userId.equals(userId) &
            pendingOutboxEntries.status.isNotValue(OutboxStatus.failedDlq),
      );
    } else {
      query.where(
        pendingOutboxEntries.status.isNotValue(OutboxStatus.failedDlq),
      );
    }
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }

  Stream<int> watchDlqCount({String? userId}) {
    final countExp = pendingOutboxEntries.id.count();
    final query = selectOnly(pendingOutboxEntries)..addColumns([countExp]);
    if (userId != null && userId.isNotEmpty) {
      query.where(
        pendingOutboxEntries.userId.equals(userId) &
            pendingOutboxEntries.status.equals(OutboxStatus.failedDlq),
      );
    } else {
      query.where(pendingOutboxEntries.status.equals(OutboxStatus.failedDlq));
    }
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }

  Future<bool> hasPendingForUser(String userId) async {
    final rows = await (select(pendingOutboxEntries)
          ..where((tbl) => tbl.userId.equals(userId))
          ..limit(1))
        .get();
    return rows.isNotEmpty;
  }

  Future<List<PendingOutboxEntry>> getAllEntries({String? userId}) {
    final query = select(pendingOutboxEntries);
    if (userId != null && userId.isNotEmpty) {
      query.where((tbl) => tbl.userId.equals(userId));
    }
    return query.get();
  }
}
