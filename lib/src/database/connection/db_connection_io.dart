import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'db_connection.dart';

/// Native (Android, iOS, macOS, Windows, Linux) SQLite FFI connection.
///
/// When [encryptionKey] is provided (requires `sqlcipher_flutter_libs` or
/// `sqlite3mc` native binary), `PRAGMA key` is applied and `PRAGMA cipher_version`
/// is verified before any queries run.
QueryExecutor openPlatformDatabase({
  required String name,
  bool shareAcrossIsolates = true,
  void Function(DbOpenMetadata metadata)? onOpened,
  Future<Uint8List?> Function()? initializeSeedBytes,
  String? encryptionKey,
  bool verifyCipher = true,
}) {
  onOpened?.call(const DbOpenMetadata(platformStorageMode: 'native_sqlite_ffi'));

  return driftDatabase(
    name: name,
    native: DriftNativeOptions(
      shareAcrossIsolates: shareAcrossIsolates,
      setup: encryptionKey == null
          ? null
          : (rawDb) {
              final escaped = encryptionKey.replaceAll("'", "''");
              rawDb.execute("PRAGMA key = '$escaped';");
              if (verifyCipher) {
                final version = rawDb.select('PRAGMA cipher_version;');
                if (version.isEmpty) {
                  throw StateError(
                    'SQLCipher / SQLite3MultipleCiphers is not active; '
                    'refusing to open encrypted database in plaintext.',
                  );
                }
              }
            },
      databasePath: () async {
        final dir = await getApplicationDocumentsDirectory();
        final file = File(p.join(dir.path, '$name.sqlite'));
        if (!await file.exists() && initializeSeedBytes != null) {
          final seed = await initializeSeedBytes();
          if (seed != null && seed.isNotEmpty) {
            await file.parent.create(recursive: true);
            await file.writeAsBytes(seed, flush: true);
          }
        }
        return file.path;
      },
    ),
  );
}

/// Opens an in-memory SQLite database on native/VM for deterministic tests.
QueryExecutor openInMemoryDatabase() => NativeDatabase.memory();
