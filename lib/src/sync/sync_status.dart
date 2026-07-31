/// High-level synchronization lifecycle phases exposed to UI banners/badges.
enum SyncPhase {
  idle,
  syncing,
  offline,
  sessionExpired,
  actionRequired,
  error,
}

/// Immutable snapshot of background and outbox sync state.
class SyncStatus {
  final SyncPhase phase;
  final double progress;
  final int pendingCount;
  final int dlqCount;
  final int? lastSyncedAtMs;
  final String? message;

  const SyncStatus({
    this.phase = SyncPhase.idle,
    this.progress = 0.0,
    this.pendingCount = 0,
    this.dlqCount = 0,
    this.lastSyncedAtMs,
    this.message,
  });

  SyncStatus copyWith({
    SyncPhase? phase,
    double? progress,
    int? pendingCount,
    int? dlqCount,
    int? lastSyncedAtMs,
    String? message,
    bool clearMessage = false,
  }) {
    return SyncStatus(
      phase: phase ?? this.phase,
      progress: progress ?? this.progress,
      pendingCount: pendingCount ?? this.pendingCount,
      dlqCount: dlqCount ?? this.dlqCount,
      lastSyncedAtMs: lastSyncedAtMs ?? this.lastSyncedAtMs,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SyncStatus &&
        other.phase == phase &&
        other.progress == progress &&
        other.pendingCount == pendingCount &&
        other.dlqCount == dlqCount &&
        other.lastSyncedAtMs == lastSyncedAtMs &&
        other.message == message;
  }

  @override
  int get hashCode => Object.hash(
        phase,
        progress,
        pendingCount,
        dlqCount,
        lastSyncedAtMs,
        message,
      );
}
