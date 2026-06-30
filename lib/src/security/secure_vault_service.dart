import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/offline_storage_keys.dart';
import '../config/offline_storage_logger.dart';

/// Platform-agnostic contract for storing authentication tokens and secrets
/// in OS hardware-backed vaults (KeyStore / Keychain / DPAPI / WebCrypto).
abstract class SecureVaultService {
  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> delete(String key);
  Future<bool> containsKey(String key);
  Future<void> deleteAll();

  Future<void> saveAuthToken(String token);
  Future<String?> getAuthToken();
  Future<void> saveDeviceToken(String token);
  Future<String?> getDeviceToken();
  Future<void> saveActiveUserId(String userId);
  Future<String?> getActiveUserId();
  Future<bool> isDifferentUser(String nextUserId);
  Future<void> clearSessionSecrets();
}

/// Production [SecureVaultService] backed by [FlutterSecureStorage].
class FlutterSecureVaultService implements SecureVaultService {
  static const String _activeUserIdKey = 'secure_active_user_id';

  final FlutterSecureStorage _storage;
  final OfflineStorageKeys _keys;

  FlutterSecureVaultService({
    FlutterSecureStorage? storage,
    OfflineStorageKeys keys = const OfflineStorageKeys(),
  }) : _keys = keys,
       _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(
              encryptedSharedPreferences: true,
              resetOnError: true,
            ),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
            mOptions: MacOsOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  @override
  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e, stack) {
      OfflineStorageLogger.global.error('SecureVault write failed for key: $key', error: e, stackTrace: stack);
      rethrow;
    }
  }

  @override
  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException catch (e, stack) {
      OfflineStorageLogger.global.error('SecureVault read failed for key: $key', error: e, stackTrace: stack);
      if (!_isRecoverableKeyCorruption(e)) rethrow;
      await _safeDeleteCorruptedKey(key);
      return null;
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'SecureVault unexpected read error for key: $key',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e, stack) {
      OfflineStorageLogger.global.error('SecureVault delete failed for key: $key', error: e, stackTrace: stack);
      rethrow;
    }
  }

  @override
  Future<bool> containsKey(String key) async {
    try {
      return await _storage.containsKey(key: key);
    } catch (e, stack) {
      OfflineStorageLogger.global.error('SecureVault containsKey failed for key: $key', error: e, stackTrace: stack);
      rethrow;
    }
  }

  @override
  Future<void> deleteAll() async {
    try {
      await _storage.deleteAll();
    } catch (e, stack) {
      OfflineStorageLogger.global.error('SecureVault deleteAll failed', error: e, stackTrace: stack);
      rethrow;
    }
  }

  @override
  Future<void> saveAuthToken(String token) async {
    await write(_keys.authToken, token);
  }

  @override
  Future<String?> getAuthToken() async {
    return read(_keys.authToken);
  }

  @override
  Future<void> saveDeviceToken(String token) async {
    await write(_keys.deviceId, token);
  }

  @override
  Future<String?> getDeviceToken() async {
    return read(_keys.deviceId);
  }

  @override
  Future<void> saveActiveUserId(String userId) async {
    await write(_activeUserIdKey, userId);
  }

  @override
  Future<String?> getActiveUserId() async {
    return read(_activeUserIdKey);
  }

  @override
  Future<bool> isDifferentUser(String nextUserId) async {
    final currentUserId = await getActiveUserId();
    return currentUserId != null &&
        currentUserId.isNotEmpty &&
        currentUserId != nextUserId;
  }

  @override
  Future<void> clearSessionSecrets() async {
    await delete(_keys.authToken);
    await delete(_activeUserIdKey);
  }

  Future<void> _safeDeleteCorruptedKey(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e, stack) {
      OfflineStorageLogger.global.error(
        'SecureVault failed to remove corrupted key: $key',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  bool _isRecoverableKeyCorruption(PlatformException error) {
    final description =
        '${error.code} ${error.message ?? ''} ${error.details ?? ''}'
            .toLowerCase();
    return description.contains('badpaddingexception') ||
        description.contains('invalidkeyexception') ||
        description.contains('keypermanentlyinvalidated') ||
        description.contains('cannot decrypt');
  }
}
