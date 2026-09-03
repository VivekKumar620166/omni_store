# omni_store

[![pub package](https://img.shields.io/pub/v/omni_store.svg)](https://pub.dev/packages/omni_store)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Unified offline-first storage, reactive key-value cache, hardware-backed security, AES-256-GCM encrypted backups, and priority outbox synchronization for Flutter.

Built on Drift (SQLite FFI with WAL) on native platforms and SQLite WASM with IndexedDB on Web, `omni_store` brings structured SQL, reactive key-value preferences, bounded media caching, and reliable background sync into a single, dependency-free package.

---

## Core Capabilities

- **Cross-Platform Engine**: Runs on Android, iOS, macOS, Windows, Linux, and Web (WASM + Service Worker).
- **ACID SQLite and Background Isolates**: Safe concurrent reads and writes using WAL mode without blocking the UI thread.
- **Reactive Key-Value Store**: Watch individual keys with `SettingsDao.watchValue()` and automatic TTL expiration.
- **Optional Encryption-at-Rest**: Pass an `encryptionKey` to `openPlatformDatabase()` for SQLCipher or SQLite3MC with `PRAGMA cipher_version` verification.
- **AES-256-GCM Emergency Backups**: Export and restore user-scoped outbox mutations protected by PBKDF2-HMAC-SHA256 (310,000 iterations) and authenticated AAD.
- **Hardware-Backed Secure Vault**: Store tokens and session secrets in Android KeyStore, Apple Keychain, Windows DPAPI, or WebCrypto.
- **Priority Outbox Sync Engine**: Exponential backoff, dead-letter queue handling, server-client clock skew tracking, and a customizable `SyncStatusBanner` widget.
- **Zero App Coupling**: Inject custom logging (`OfflineStorageLogger`), storage keys (`OfflineStorageKeys`), and banner themes (`SyncBannerTheme`).

---

## Installation

Add `omni_store` to your `pubspec.yaml`:

```yaml
dependencies:
  omni_store: ^0.1.1
```

Or install from the command line:

```bash
flutter pub add omni_store
```

---

## Quick Start

### 1. Initialize Database and Logger

```dart
import 'package:omni_store/omni_store.dart';

Future<void> main() async {
  OfflineStorageLogger.global = OfflineStorageLogger.debugDefault;

  final db = AppDatabase(
    openPlatformDatabase(
      name: 'app_offline_db',
      // Optional: enable SQLCipher / SQLite3MC encryption-at-rest
      // encryptionKey: await vault.read('db_key'),
    ),
  );
}
```

### 2. Reactive Key-Value Store with TTL

```dart
await db.settingsDao.setRawValue(
  namespace: 'prefs',
  key: 'dark_mode',
  value: true,
  valueType: 'bool',
  ttl: const Duration(hours: 24),
);

db.settingsDao
    .watchValue<bool>(namespace: 'prefs', key: 'dark_mode')
    .listen((isDark) {
  // React to key updates automatically
});
```

### 3. AES-256-GCM Encrypted Emergency Backup

```dart
final backup = EmergencyBackupService(db, vault);

final encryptedJson = await backup.exportPendingOutboxJson(
  passphrase: 'your-strong-passphrase-12+',
);

await backup.restorePendingOutboxJson(
  encryptedJson,
  passphrase: 'your-strong-passphrase-12+',
);
```

### 4. Live Sync Status Banner

```dart
SyncStatusBanner(
  statusStream: syncEngine.statusStream,
  theme: const SyncBannerTheme(
    primary: Color(0xFF1565C0),
    warning: Color(0xFFED6C02),
    error: Color(0xFFD32F2F),
  ),
  onRetrySync: () => syncEngine.syncNow(),
)
```

---

## License

MIT License. See [LICENSE](LICENSE) for full details.
