import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import '../config/offline_storage_logger.dart';

import '../config/offline_storage_config.dart';
import '../database/app_database.dart';
import '../database/daos/catalog_dao.dart';
import '../database/tables/pending_outbox_table.dart';
import '../network/clock_skew_tracker.dart';
import '../network/network_monitor.dart';
import '../security/checksum_util.dart';
import '../security/secure_vault_service.dart';
import '../security/uuid_generator.dart';
import 'attachment_sync_handler.dart';
import 'sync_status.dart';

/// Result returned by a remote outbox transport executor.
class OutboxDispatchResult {
  final bool success;
  final bool isUnauthorized;
  final String? errorMessage;

  const OutboxDispatchResult.ok()
      : success = true,
        isUnauthorized = false,
        errorMessage = null;

  const OutboxDispatchResult.unauthorized([this.errorMessage])
      : success = false,
        isUnauthorized = true;

  const OutboxDispatchResult.failure(this.errorMessage)
      : success = false,
        isUnauthorized = false;
}

/// Callback executing a single outbox mutation against the remote API.
typedef OutboxDispatcher = Future<OutboxDispatchResult> Function(
  PendingOutboxEntry entry,
  String resolvedPayloadJson,
  String idempotencyKey,
);

/// Callback fetching full or delta server items for app-level local sync.
typedef ServerCatalogFetcher = Future<List<Map<String, dynamic>>> Function(
  String entityType,
);

/// Summary of one full Push-First -> Pull-Later synchronization pass.
class SyncCycleSummary {
  final int pushedCount;
  final int failedOrDlqCount;
  final bool pausedForSessionExpiry;
  final CatalogSyncBatchReport? pullReport;

  const SyncCycleSummary({
    required this.pushedCount,
    required this.failedOrDlqCount,
    required this.pausedForSessionExpiry,
    this.pullReport,
  });
}

/// Core offline-first synchronization orchestrator.
///
/// Enforces:
/// - Single-flight execution (no overlapping sync runs)
/// - `IN_FLIGHT` crash recovery on startup/run
/// - Priority Push-First -> Pull-Later flow
/// - Attachment upload before order/visit dispatch
/// - Safe `401` pause without dropping or incrementing retries on outbox items
/// - Exponential retry backoff & DLQ isolation
/// - App-level server snapshot diffing (`syncBatchId` + checksum skip + dirty guard)
class SyncEngine {
  final AppDatabase _db;
  final SecureVaultService _vault;
  final NetworkMonitor _network;
  final ClockSkewTracker _clock;
  final OfflineStorageConfig _config;
  final OutboxDispatcher _dispatcher;
  final AttachmentSyncHandler? _attachments;
  final ServerCatalogFetcher? _catalogFetcher;
  final Future<void> Function(Duration delay) _backoffSleeper;

  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  SyncStatus _currentStatus = const SyncStatus();
  Future<SyncCycleSummary>? _inFlightSync;
  bool _isPausedForAuth = false;
  bool _disposed = false;

  SyncEngine({
    required AppDatabase database,
    required SecureVaultService vault,
    required NetworkMonitor networkMonitor,
    required OutboxDispatcher dispatcher,
    ClockSkewTracker? clockSkewTracker,
    OfflineStorageConfig config = const OfflineStorageConfig(),
    AttachmentSyncHandler? attachmentHandler,
    ServerCatalogFetcher? catalogFetcher,
    Future<void> Function(Duration delay)? backoffSleeper,
  })  : _db = database,
        _vault = vault,
        _network = networkMonitor,
        _dispatcher = dispatcher,
        _clock = clockSkewTracker ?? ClockSkewTracker(),
        _config = config,
        _attachments = attachmentHandler,
        _catalogFetcher = catalogFetcher,
        _backoffSleeper = backoffSleeper ?? Future<void>.delayed;

  Stream<SyncStatus> get statusStream => _statusController.stream;
  SyncStatus get currentStatus => _currentStatus;
  bool get isPausedForAuth => _isPausedForAuth;

  /// Atomically enqueues an offline mutation into `pending_outbox` and pins any
  /// local media attachments so LRU cache pruning protects them until synced.
  Future<String> enqueueOfflineMutation({
    required String entityType,
    required String operation,
    required String payloadJson,
    int priority = OutboxPriority.medium,
    int payloadVersion = 1,
    List<String> attachmentPaths = const [],
    String? userId,
    String? idempotencyKey,
  }) async {
    final effectiveUserId = userId ?? (await _vault.getActiveUserId()) ?? '';
    final nowMs = _clock.correctedNowMs;
    final id = await _db.outboxDao.enqueue(
      userId: effectiveUserId,
      entityType: entityType,
      operation: operation,
      payloadJson: payloadJson,
      priority: priority,
      payloadVersion: payloadVersion,
      localFilePathsJson: jsonEncode(attachmentPaths),
      idempotencyKey: idempotencyKey,
      nowMs: nowMs,
    );
    if (attachmentPaths.isNotEmpty && _attachments != null) {
      await _attachments.pinAttachments(attachmentPaths);
    }
    await _refreshStatusCounts(phase: _currentStatus.phase);
    return id;
  }

  /// Pauses outbox processing safely on `401` without modifying retry counts.
  void pauseForSessionExpired() {
    _isPausedForAuth = true;
    _emitStatus(
      _currentStatus.copyWith(
        phase: SyncPhase.sessionExpired,
        message: 'Session expired. Re-login to sync pending offline data.',
      ),
    );
  }

  /// Resumes outbox synchronization after user re-authenticates.
  Future<SyncCycleSummary> resumeAfterReLogin({
    String? catalogEntityType,
  }) {
    _isPausedForAuth = false;
    return syncNow(catalogEntityType: catalogEntityType);
  }

  /// Checks whether switching to [nextUserId] is blocked by pending outbox data
  /// belonging to another user.
  Future<bool> hasUnsyncedDataForAnotherUser(String nextUserId) async {
    final currentUserId = await _vault.getActiveUserId();
    if (currentUserId == null ||
        currentUserId.isEmpty ||
        currentUserId == nextUserId) {
      return false;
    }
    return _db.outboxDao.hasPendingForUser(currentUserId);
  }

  /// Runs one complete single-flight Push-First -> Pull-Later sync pass.
  Future<SyncCycleSummary> syncNow({String? catalogEntityType}) {
    final existing = _inFlightSync;
    if (existing != null) return existing;

    final future = _runSyncCycle(catalogEntityType: catalogEntityType)
        .whenComplete(() {
      _inFlightSync = null;
    });
    _inFlightSync = future;
    return future;
  }

  Future<SyncCycleSummary> _runSyncCycle({String? catalogEntityType}) async {
    if (_isPausedForAuth) {
      await _refreshStatusCounts(
        phase: SyncPhase.sessionExpired,
        message: 'Session expired. Pending changes paused safely.',
      );
      return const SyncCycleSummary(
        pushedCount: 0,
        failedOrDlqCount: 0,
        pausedForSessionExpiry: true,
      );
    }

    final online = await _network.checkConnectivity();
    if (!online) {
      await _refreshStatusCounts(
        phase: SyncPhase.offline,
        message: 'Offline mode. Pending actions remain queued safely.',
      );
      return const SyncCycleSummary(
        pushedCount: 0,
        failedOrDlqCount: 0,
        pausedForSessionExpiry: false,
      );
    }

    final activeUserId = await _vault.getActiveUserId();
    // 1. Recover any stale IN_FLIGHT entries left by an unexpected app kill.
    await _db.outboxDao.resetStaleInFlight(
      _config.staleInFlightTimeout,
      nowMs: _clock.correctedNowMs,
    );

    final pending = await _db.outboxDao.getPendingBatch(
      limit: 50,
      userId: activeUserId,
    );

    final totalWork = pending.length + (catalogEntityType != null ? 1 : 0);
    var completedWork = 0;
    var pushed = 0;
    var failed = 0;

    await _refreshStatusCounts(
      phase: SyncPhase.syncing,
      progress: totalWork == 0 ? 1.0 : 0.0,
      clearMessage: true,
    );

    // 2. Push First: drain prioritized outbox before pulling remote catalog.
    for (final entry in pending) {
      if (_isPausedForAuth) {
        return SyncCycleSummary(
          pushedCount: pushed,
          failedOrDlqCount: failed,
          pausedForSessionExpiry: true,
        );
      }

      await _db.outboxDao.markInFlight(entry.id, nowMs: _clock.correctedNowMs);

      String effectivePayload = entry.payloadJson;
      try {
        if (_attachments != null) {
          effectivePayload = await _attachments.uploadPendingAttachments(entry);
        }

        final result = await _dispatcher(entry, effectivePayload, entry.id);

        if (result.isUnauthorized) {
          await _db.outboxDao.pauseInFlightAsPending(
            entry.id,
            reason: result.errorMessage ?? 'Unauthorized (401)',
            nowMs: _clock.correctedNowMs,
          );
          pauseForSessionExpired();
          return SyncCycleSummary(
            pushedCount: pushed,
            failedOrDlqCount: failed,
            pausedForSessionExpiry: true,
          );
        }

        if (result.success) {
          await _db.outboxDao.markCompleted(entry.id);
          pushed++;
        } else {
          failed++;
          await _handleRetryOrDlq(
            entry,
            result.errorMessage ?? 'Sync dispatch failed',
          );
        }
      } catch (e, stack) {
        OfflineStorageLogger.global.error(
          'SyncEngine error dispatching ${entry.id}',
          error: e,
          stackTrace: stack,
        );
        failed++;
        await _handleRetryOrDlq(entry, e.toString());
      }

      completedWork++;
      await _refreshStatusCounts(
        phase: SyncPhase.syncing,
        progress: totalWork == 0 ? 1.0 : completedWork / totalWork,
      );
    }

    // 3. Pull Later: sync server catalog snapshot without touching pending outbox.
    CatalogSyncBatchReport? pullReport;
    if (catalogEntityType != null && _catalogFetcher != null) {
      try {
        final rawItems = await _catalogFetcher(catalogEntityType);
        final batchId = UuidGenerator.v4();
        final nowMs = _clock.correctedNowMs;
        final companions = rawItems.map((item) {
          final id = item['id'].toString();
          final payloadJson = ChecksumUtil.canonicalJson(item);
          return SyncCatalogEntriesCompanion.insert(
            entityType: catalogEntityType,
            id: id,
            userId: Value(activeUserId ?? ''),
            title: (item['title'] ?? item['name'] ?? '').toString(),
            subtitle: Value((item['subtitle'] ?? '').toString()),
            division: Value((item['division'] ?? '').toString()),
            category: Value((item['category'] ?? '').toString()),
            price: Value((item['price'] as num?)?.toDouble()),
            stockQty: Value((item['stockQty'] as num?)?.toInt()),
            expiryEpochMs: Value((item['expiryEpochMs'] as num?)?.toInt()),
            payloadJson: payloadJson,
            checksum: ChecksumUtil.digestJson(item),
            syncBatchId: batchId,
            updatedAtMs: nowMs,
          );
        }).toList(growable: false);

        pullReport = await _db.catalogDao.syncServerSnapshot(
          entityType: catalogEntityType,
          syncBatchId: batchId,
          incomingRows: companions,
          chunkSize: _config.maxSyncBatchChunkSize,
        );
      } catch (e, stack) {
        OfflineStorageLogger.global.error(
          'Catalog pull sync failed for $catalogEntityType',
          error: e,
          stackTrace: stack,
        );
        await _refreshStatusCounts(
          phase: SyncPhase.error,
          message: 'Catalog sync failed: $e',
        );
        return SyncCycleSummary(
          pushedCount: pushed,
          failedOrDlqCount: failed,
          pausedForSessionExpiry: false,
        );
      }
    }

    final remainingDlq = await _db.outboxDao.getDlqEntries(userId: activeUserId);
    final finalPhase = remainingDlq.isNotEmpty
        ? SyncPhase.actionRequired
        : SyncPhase.idle;

    await _refreshStatusCounts(
      phase: finalPhase,
      progress: 1.0,
      lastSyncedAtMs: _clock.correctedNowMs,
      clearMessage: finalPhase == SyncPhase.idle,
      message: finalPhase == SyncPhase.actionRequired
          ? '${remainingDlq.length} offline item(s) need attention.'
          : null,
    );

    return SyncCycleSummary(
      pushedCount: pushed,
      failedOrDlqCount: failed,
      pausedForSessionExpiry: false,
      pullReport: pullReport,
    );
  }

  Future<void> _handleRetryOrDlq(PendingOutboxEntry entry, String error) async {
    final nextStatus = await _db.outboxDao.markRetryOrDlq(
      id: entry.id,
      error: error,
      maxRetries: _config.maxOutboxRetries,
      nowMs: _clock.correctedNowMs,
    );
    if (nextStatus == OutboxStatus.pending) {
      final delay = ClockSkewTracker.computeBackoff(entry.retryCount, _config);
      await _backoffSleeper(delay);
    }
  }

  Future<void> _refreshStatusCounts({
    required SyncPhase phase,
    double? progress,
    int? lastSyncedAtMs,
    String? message,
    bool clearMessage = false,
  }) async {
    final activeUserId = await _vault.getActiveUserId();
    final all = await _db.outboxDao.getAllEntries(userId: activeUserId);
    final dlqCount =
        all.where((e) => e.status == OutboxStatus.failedDlq).length;
    final pendingCount = all.length - dlqCount;

    _emitStatus(
      _currentStatus.copyWith(
        phase: phase,
        progress: progress ?? _currentStatus.progress,
        pendingCount: pendingCount,
        dlqCount: dlqCount,
        lastSyncedAtMs: lastSyncedAtMs ?? _currentStatus.lastSyncedAtMs,
        message: message,
        clearMessage: clearMessage,
      ),
    );
  }

  void _emitStatus(SyncStatus status) {
    if (_disposed || _statusController.isClosed) return;
    _currentStatus = status;
    _statusController.add(status);
  }

  void dispose() {
    _disposed = true;
    _statusController.close();
  }
}
