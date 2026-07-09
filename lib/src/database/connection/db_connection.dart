import 'package:drift/drift.dart';

import 'db_connection_unsupported.dart'
    if (dart.library.js_interop) 'db_connection_web.dart'
    if (dart.library.ffi) 'db_connection_io.dart' as impl;

/// Diagnostics snapshot describing how Drift opened its backing storage.
class DbOpenMetadata {
  final String platformStorageMode;
  final List<String> missingBrowserFeatures;

  const DbOpenMetadata({
    required this.platformStorageMode,
    this.missingBrowserFeatures = const [],
  });
}

/// Opens the platform-appropriate [QueryExecutor] across Mobile, Desktop, and Web
/// without importing `dart:io` into shared application code.
QueryExecutor openPlatformDatabase({
  required String name,
  bool shareAcrossIsolates = true,
  void Function(DbOpenMetadata metadata)? onOpened,
  Future<Uint8List?> Function()? initializeSeedBytes,
}) {
  return impl.openPlatformDatabase(
    name: name,
    shareAcrossIsolates: shareAcrossIsolates,
    onOpened: onOpened,
    initializeSeedBytes: initializeSeedBytes,
  );
}

/// Opens an isolated in-memory database for unit & migration tests.
QueryExecutor openInMemoryDatabase() => impl.openInMemoryDatabase();
