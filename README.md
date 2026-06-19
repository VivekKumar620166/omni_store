# offline_storage_core

Production-ready offline-first storage and sync engine for Flutter (Android, iOS, macOS, Windows, Linux, and Web WASM).

## Features

- **ACID SQLite + WAL + Background Isolate**: Built on `drift` with `sqlite3` FFI on native and `sqlite3.wasm` + `drift_worker.js` on Web.
- **Reactive Key-Value & Single-Key Watching**: `SettingsDao.watchValue()` provides `Hive.box.watch(key: ...)` parity with TTL expiration.
- **Optional Encryption-at-Rest**: Pass `encryptionKey` to `openPlatformDatabase()` (with `sqlcipher_flutter_libs` or `sqlite3mc`) and automatic `PRAGMA cipher_version;` verification.
- **AES-256-GCM Emergency Backups**: `EmergencyBackupService` uses PBKDF2-HMAC-SHA256 (310,000 iterations) + AES-256-GCM + AAD for user-scoped outbox export/restore.
- **Hardware-Backed Secure Vault**: `FlutterSecureVaultService` stores auth tokens and secrets in KeyStore / Keychain / DPAPI / WebCrypto.
- **Outbox Sync Engine & Dead-Letter Queue**: Priority-ordered mutations, exponential backoff, clock-skew tracking, and `SyncStatusBanner` widget.
- **Zero App Coupling**: Injectable `OfflineStorageLogger`, `OfflineStorageKeys`, and `SyncBannerTheme`.

## Quick Start

```dart
import 'package:offline_storage_core/offline_storage_core.dart';

Future<void> main() async {
  OfflineStorageLogger.global = OfflineStorageLogger.debugDefault;
  final db = AppDatabase(openPlatformDatabase(name: 'app_offline'));
  await db.settingsDao.setRawValue(
    namespace: 'prefs',
    key: 'theme_mode',
    value: 'dark',
    valueType: 'string',
  );
}
```
