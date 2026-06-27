/// Default storage key names used by [SecureVaultService] and
/// [LegacyHiveMigrator].
///
/// Apps can pass their own [OfflineStorageKeys] instance to override any key
/// without modifying the package.
class OfflineStorageKeys {
  final String authToken;
  final String refreshToken;
  final String userData;
  final String deviceId;
  final String biometricEnabled;
  final String legacySettingsBox;
  final String legacyUserBox;
  final String legacyCacheBox;
  final String legacyOutboxBox;

  const OfflineStorageKeys({
    this.authToken = 'auth_token',
    this.refreshToken = 'refresh_token',
    this.userData = 'user_data',
    this.deviceId = 'device_id',
    this.biometricEnabled = 'biometric_enabled',
    this.legacySettingsBox = 'app_settings',
    this.legacyUserBox = 'user_box',
    this.legacyCacheBox = 'cache_box',
    this.legacyOutboxBox = 'offline_queue',
  });
}
