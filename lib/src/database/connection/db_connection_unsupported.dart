import 'package:drift/drift.dart';

import 'db_connection.dart';

QueryExecutor openPlatformDatabase({
  required String name,
  bool shareAcrossIsolates = true,
  void Function(DbOpenMetadata metadata)? onOpened,
  Future<Uint8List?> Function()? initializeSeedBytes,
}) {
  throw UnsupportedError('No database driver available on this platform.');
}

QueryExecutor openInMemoryDatabase() {
  throw UnsupportedError('In-memory SQLite is unavailable on this platform.');
}
