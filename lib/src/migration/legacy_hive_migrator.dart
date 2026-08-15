import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import '../config/offline_storage_keys.dart';
import '../config/offline_storage_logger.dart';

import '../database/app_database.dart';
import '../security/secure_vault_service.dart';

/// Contract allowing callers/tests to inject any remaining legacy key-value map
/// during a one-time upgrade from older unencrypted storage into Drift + Vault.
abstract class LegacyKeyValueSource {
  Future<Map<String, dynamic>> readAllEntries();

  Future<void> deleteSource();
}

/// Reads the legacy `app_cache` Hive box and removes only that box after its
/// contents have been copied and verified.
class HiveLegacyKeyValueSource implements LegacyKeyValueSource {
  static Future<void>? _initialization;

  final String boxName;

  HiveLegacyKeyValueSource({this.boxName = 'app_cache'});

  Future<Box<dynamic>> _openBox() async {
    try {
      await (_initialization ??= Hive.initFlutter());
    } catch (_) {
      _initialization = null;
      rethrow;
    }
    return Hive.openBox<dynamic>(boxName);
  }

  @override
  Future<Map<String, dynamic>> readAllEntries() async {
    final box = await _openBox();
    final entries = <String, dynamic>{};
    for (final entry in box.toMap().entries) {
      if (entry.key is! String) {
        throw FormatException(
          'Legacy Hive box "$boxName" contains a non-string key.',
        );
      }
      entries[entry.key as String] = entry.value;
    }
    return entries;
  }

  @override
  Future<void> deleteSource() async {
    if (Hive.isBoxOpen(boxName)) {
      await Hive.box<dynamic>(boxName).close();
    }
    await Hive.deleteBoxFromDisk(boxName);
  }
}

/// Performs an idempotent one-time upgrade from legacy storage into Drift
/// (`app_settings_entries`) and [SecureVaultService]. The old box is retained
/// until every copied value has been verified.
class LegacyHiveMigrator {
  static const String _migrationMarkerKey = 'legacy_hive_migrated_v1';

  final AppDatabase _db;
  final SecureVaultService _vault;
  final OfflineStorageKeys _keys;

  LegacyHiveMigrator({
    required AppDatabase database,
    required SecureVaultService vault,
    OfflineStorageKeys keys = const OfflineStorageKeys(),
  }) : _db = database,
       _vault = vault,
       _keys = keys;

  Future<bool> hasCompletedMigration() {
    return _db.settingsDao.containsKey(
      namespace: _keys.legacyCacheBox,
      key: _migrationMarkerKey,
    );
  }

  Future<int> runIfNeeded({LegacyKeyValueSource? legacySource}) async {
    if (await hasCompletedMigration()) return 0;

    final source = legacySource ?? HiveLegacyKeyValueSource();
    var migratedCount = 0;
    try {
      final entries = await source.readAllEntries();
      for (final entry in entries.entries) {
        final key = entry.key;
        final value = entry.value;

        if (key == _keys.authToken && value != null) {
          if (value is! String) {
            throw FormatException('Legacy auth token is not a string.');
          }
          await _vault.saveAuthToken(value);
          if (await _vault.getAuthToken() != value) {
            throw StateError('Could not verify migrated auth token.');
          }
        } else if (key == _keys.deviceId && value != null) {
          if (value is! String) {
            throw FormatException('Legacy device token is not a string.');
          }
          await _vault.saveDeviceToken(value);
          if (await _vault.getDeviceToken() != value) {
            throw StateError('Could not verify migrated device token.');
          }
        } else if (key != _keys.authToken &&
            key != _keys.deviceId) {
          final encodedValue = jsonEncode(value);
          await _db.settingsDao.setRawValue(
            namespace: _keys.legacyCacheBox,
            key: key,
            value: value,
            valueType: _inferValueType(value),
          );
          final stored = await _db.settingsDao.getRawEntry(
            namespace: _keys.legacyCacheBox,
            key: key,
          );
          if (stored?.valueJson != encodedValue) {
            throw StateError('Could not verify migrated Hive key "$key".');
          }
        }
        migratedCount++;
      }

      await source.deleteSource();
      await _db.settingsDao.setRawValue(
        namespace: _keys.legacyCacheBox,
        key: _migrationMarkerKey,
        value: true,
        valueType: 'bool',
      );
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'LegacyHiveMigrator failed',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(e, stack);
    }
    return migratedCount;
  }

  String _inferValueType(dynamic value) {
    if (value == null) return 'null';
    if (value is bool) return 'bool';
    if (value is int) return 'int';
    if (value is double) return 'double';
    if (value is List) return 'list';
    if (value is Map) return 'map';
    return 'string';
  }
}
