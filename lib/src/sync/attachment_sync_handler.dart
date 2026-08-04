import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Uploads a local attachment path (or Web blob key) and returns its remote URL.
typedef AttachmentUploader = Future<String> Function(String localPath);

/// Handles uploading offline photo/signature attachments linked to an outbox
/// mutation before the main order/visit payload is submitted.
class AttachmentSyncHandler {
  final AppDatabase _db;
  final AttachmentUploader _uploader;

  const AttachmentSyncHandler({
    required AppDatabase database,
    required AttachmentUploader uploader,
  })  : _db = database,
        _uploader = uploader;

  /// Marks [localPaths] as pinned in `media_cache_entries` so LRU pruning
  /// cannot evict files still required by pending offline submissions.
  Future<void> pinAttachments(List<String> localPaths) async {
    if (localPaths.isEmpty) return;
    await _db.runWriteLocked(() async {
      for (final path in localPaths) {
        await (_db.update(_db.mediaCacheEntries)
              ..where((tbl) => tbl.localPath.equals(path)))
            .write(const MediaCacheEntriesCompanion(isPinned: Value(true)));
      }
    });
  }

  /// Releases pin locks once the parent outbox mutation succeeds.
  Future<void> unpinAttachments(List<String> localPaths) async {
    if (localPaths.isEmpty) return;
    await _db.runWriteLocked(() async {
      for (final path in localPaths) {
        await (_db.update(_db.mediaCacheEntries)
              ..where((tbl) => tbl.localPath.equals(path)))
            .write(const MediaCacheEntriesCompanion(isPinned: Value(false)));
      }
    });
  }

  /// Uploads every pending attachment in [entry.localFilePathsJson], patches
  /// any matching local path placeholders inside `payloadJson` with uploaded
  /// remote URLs, and returns the updated payload JSON.
  Future<String> uploadPendingAttachments(PendingOutboxEntry entry) async {
    final decoded = jsonDecode(entry.localFilePathsJson);
    if (decoded is! List || decoded.isEmpty) {
      return entry.payloadJson;
    }

    final remaining = decoded.map((e) => e.toString()).toList();
    var updatedPayload = entry.payloadJson;

    for (final localPath in List<String>.from(remaining)) {
      final remoteUrl = await _uploader(localPath);
      updatedPayload = updatedPayload.replaceAll(localPath, remoteUrl);
      remaining.remove(localPath);

      // Persist incremental upload progress so partial uploads do not re-run.
      await _db.outboxDao.updatePayloadAndAttachments(
        id: entry.id,
        payloadJson: updatedPayload,
        localFilePathsJson: jsonEncode(remaining),
      );
      await unpinAttachments([localPath]);
    }

    return updatedPayload;
  }
}
