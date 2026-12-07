import 'dart:io';

import '../config/offline_storage_logger.dart';

Future<void> deleteCachedDiskFile(String path) async {
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (error, stackTrace) {
    OfflineStorageLogger.global.warning(
      'Failed to delete cached disk file "$path"',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
