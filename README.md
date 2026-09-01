# omni_store

[![pub package](https://img.shields.io/pub/v/omni_store.svg)](https://pub.dev/packages/omni_store)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

**Offline-first storage, reactive key-value cache, hardware-backed security, AES-256-GCM backups, and priority outbox sync for Flutter.**

Built on top of **Drift (SQLite FFI + WAL)** on native platforms and **SQLite WASM + IndexedDB** on Web, `omni_store` unifies structured SQL, reactive key-value preferences, media caching, and reliable background synchronization under one clean API.

---

## Features

- **Cross-Platform**: Android, iOS, macOS, Windows, Linux, and Web (WASM + Service Worker).
- **ACID SQLite + Background Isolate**: Safe concurrent reads/writes with WAL mode and zero UI jank.
- **Reactive Key-Value Store**: `SettingsDao.watchValue()` streams live updates for any key with optional TTL expiration.
- **Optional Encryption-at-Rest**: Pass `encryptionKey` to `openPlatformDatabase()` for SQLCipher / SQLite3MC (`PRAGMA key` + `PRAGMA cipher_version` verification).
- **AES-256-GCM Emergency Backups**: Export and restore user-scoped outbox mutations encrypted with `PBKDF2-HMAC-SHA256` (310,000 iterations) + AAD.
- **Hardware-Backed Secure Vault**: Store tokens and secrets safely in KeyStore, Keychain, DPAPI, or WebCrypto.
- **Outbox Sync Engine & DLQ**: Priority-ordered queue, exponential backoff, clock-skew tracking, and `SyncStatusBanner` widget.
- **Zero App Coupling**: Customize logging (`OfflineStorageLogger`), keys (`OfflineStorageKeys`), and UI theme (`SyncBannerTheme`).

---

## Getting Started

Add `omni_store` to your `pubspec.yaml`:

```yaml
dependencies:
  omni_store: ^0.1.1
```

Or install via CLI:

```bash
flutter pub add omni_store
```

---

## Usage

### 1. Initialize Database & Logger

```dart
import 'package:omni_store/omni_store.dart';

Future<void> main() async {
  OfflineStorageLogger.global = OfflineStorageLogger.debugDefault;

  final db = AppDatabase(
    openPlatformDatabase(
      name: 'my_app_offline',
      // Optional: enable SQLCipher / SQLite3MC encryption-at-rest
      // encryptionKey: await vault.read('db_key'),
    ),
  );
}
```

### 2. Reactive Key-Value Store (with TTL)

```dart
// Write a value with optional expiration
await db.settingsDao.setRawValue(
  namespace: 'prefs',
  key: 'dark_mode',
  value: true,
  valueType: 'bool',
  ttl: const Duration(hours: 24),
);

// Watch a single key reactively
db.settingsDao
    .watchValue<bool>(namespace: 'prefs', key: 'dark_mode')
    .listen((isDark) {
  print('Dark mode: $isDark');
});
```

### 3. AES-256-GCM Encrypted Emergency Backup

```dart
final backup = EmergencyBackupService(db, vault);

// Export encrypted JSON envelope
final encryptedJson = await backup.exportPendingOutboxJson(
  passphrase: 'your-strong-passphrase-12+',
);

// Restore on another device or after recovery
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

MIT License. See [LICENSE](LICENSE) for details.
