/// Immutable configuration controlling offline storage, sync, and cache bounds.
class OfflineStorageConfig {
  final int maxOutboxRetries;
  final Duration staleInFlightTimeout;
  final int mediaCacheMaxBytes;
  final int defaultPageSize;
  final Duration defaultCacheTtl;
  final Duration networkProbeTimeout;
  final int maxSyncBatchChunkSize;

  const OfflineStorageConfig({
    this.maxOutboxRetries = 5,
    this.staleInFlightTimeout = const Duration(seconds: 60),
    this.mediaCacheMaxBytes = 150 * 1024 * 1024,
    this.defaultPageSize = 20,
    this.defaultCacheTtl = const Duration(hours: 24),
    this.networkProbeTimeout = const Duration(seconds: 3),
    this.maxSyncBatchChunkSize = 500,
  });
}
