import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'db_connection.dart';

/// Flutter Web SQLite WASM connection (prefers OPFS with IndexedDB fallback).
QueryExecutor openPlatformDatabase({
  required String name,
  bool shareAcrossIsolates = true,
  void Function(DbOpenMetadata metadata)? onOpened,
  Future<Uint8List?> Function()? initializeSeedBytes,
}) {
  return driftDatabase(
    name: name,
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
      onResult: (result) {
        onOpened?.call(
          DbOpenMetadata(
            platformStorageMode: result.chosenImplementation.name,
            missingBrowserFeatures: result.missingFeatures
                .map((feature) => feature.name)
                .toList(growable: false),
          ),
        );
      },
    ),
  );
}

QueryExecutor openInMemoryDatabase() {
  throw UnsupportedError('Use WasmDatabase in browser tests.');
}
