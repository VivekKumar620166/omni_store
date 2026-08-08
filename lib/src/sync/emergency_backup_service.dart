import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/tables/pending_outbox_table.dart';
import '../security/checksum_util.dart';
import '../security/secure_vault_service.dart';

/// Exports encrypted, user-scoped backups of unsynced outbox mutations.
class EmergencyBackupService {
  static const int backupFormatVersion = 2;
  static const int _payloadVersion = 1;
  static const int _pbkdf2Iterations = 310000;
  static const String _kdfName = 'PBKDF2-HMAC-SHA256';
  static const String _cipherName = 'AES-256-GCM';
  static const String _aad = 'pcd_suites_emergency_backup_v2';
  static const int _minimumPassphraseLength = 12;
  static const int _legacyMask32 = 0xffffffff;

  static final AesGcm _cipher = AesGcm.with256bits();
  static final Pbkdf2 _keyDerivation = Pbkdf2.hmacSha256(
    iterations: _pbkdf2Iterations,
    bits: 256,
  );

  final AppDatabase _db;
  final SecureVaultService _vault;

  const EmergencyBackupService(this._db, this._vault);

  /// Exports pending mutations as an authenticated, passphrase-encrypted JSON envelope.
  Future<String> exportPendingOutboxJson({required String passphrase}) async {
    _validatePassphrase(passphrase);
    final ownerId = await _requireActiveUserId();
    final entries = await _db.outboxDao.getAllEntries(userId: ownerId);
    if (await _requireActiveUserId() != ownerId) {
      throw StateError('Active user changed while exporting the backup.');
    }

    final serialized = entries
        .map(
          (e) => {
            'id': e.id,
            'userId': e.userId,
            'entityType': e.entityType,
            'operation': e.operation,
            'priority': e.priority,
            'payloadVersion': e.payloadVersion,
            'payloadJson': e.payloadJson,
            'localFilePathsJson': e.localFilePathsJson,
            'status': e.status,
            'retryCount': e.retryCount,
            'lastError': e.lastError,
            'createdAtMs': e.createdAtMs,
            'updatedAtMs': e.updatedAtMs,
          },
        )
        .toList(growable: false);
    final payload = {
      'payloadVersion': _payloadVersion,
      'exportedAtUtc': DateTime.now().toUtc().toIso8601String(),
      'userId': ownerId,
      'checksum': ChecksumUtil.digestJson(serialized),
      'entries': serialized,
    };

    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final secretKey = await _deriveKey(passphrase, salt);
    final secretBox = await _cipher.encrypt(
      utf8.encode(jsonEncode(payload)),
      secretKey: secretKey,
      nonce: _cipher.newNonce(),
      aad: utf8.encode(_aad),
    );

    return jsonEncode({
      'formatVersion': backupFormatVersion,
      'kdf': _kdfName,
      'kdfIterations': _pbkdf2Iterations,
      'cipher': _cipherName,
      'salt': base64Encode(salt),
      'nonce': base64Encode(secretBox.nonce),
      'ciphertext': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    });
  }

  /// Decrypts and restores only a backup owned by [authenticatedUserId].
  ///
  /// Legacy plaintext version-1 backups are rejected unless the caller
  /// explicitly opts in with [allowLegacyUnencrypted].
  Future<int> restoreBackupJson(
    String rawJson, {
    String? passphrase,
    bool allowLegacyUnencrypted = false,
  }) async {
    final ownerId = await _requireActiveUserId();
    final envelope = _decodeMap(rawJson, 'Invalid emergency backup envelope.');
    final version = envelope['formatVersion'];

    if (version == 1) {
      if (!allowLegacyUnencrypted) {
        throw const FormatException(
          'Unencrypted legacy backup import requires explicit opt-in.',
        );
      }
      return _restorePayload(envelope, ownerId, allowLegacyChecksum: true);
    }

    if (version != backupFormatVersion ||
        envelope['kdf'] != _kdfName ||
        envelope['kdfIterations'] != _pbkdf2Iterations ||
        envelope['cipher'] != _cipherName) {
      throw const FormatException('Unsupported emergency backup format.');
    }
    if (passphrase == null) {
      throw const FormatException('Backup passphrase is required.');
    }
    _validatePassphrase(passphrase);

    final salt = _decodeBase64(envelope['salt'], 'Invalid backup salt.');
    final nonce = _decodeBase64(envelope['nonce'], 'Invalid backup nonce.');
    final ciphertext = _decodeBase64(
      envelope['ciphertext'],
      'Invalid backup ciphertext.',
    );
    final mac = _decodeBase64(
      envelope['mac'],
      'Invalid backup authentication tag.',
    );
    if (salt.length != 16 ||
        nonce.length != _cipher.nonceLength ||
        mac.length != _cipher.macAlgorithm.macLength) {
      throw const FormatException('Invalid encrypted backup parameters.');
    }

    final secretKey = await _deriveKey(passphrase, salt);
    final cleartext = await _cipher.decrypt(
      SecretBox(ciphertext, nonce: nonce, mac: Mac(mac)),
      secretKey: secretKey,
      aad: utf8.encode(_aad),
    );
    final payload = _decodeMap(
      utf8.decode(cleartext),
      'Invalid decrypted backup payload.',
    );
    return _restorePayload(payload, ownerId);
  }

  Future<SecretKey> _deriveKey(String passphrase, List<int> salt) {
    return _keyDerivation.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );
  }

  String _legacyDigestJson(Object? payload) {
    final bytes = utf8.encode(ChecksumUtil.canonicalJson(payload));
    var h1 = 0x84222325;
    var h2 = 0xcbf29ce4;
    var h3 = 0xcbf29ce4;
    var h4 = 0x84222325;

    for (var i = 0; i < bytes.length; i++) {
      final byte = bytes[i];
      h1 = ((h1 ^ byte) * 0x000001b3) & _legacyMask32;
      h2 = ((h2 ^ (byte + i)) * 0x01000193) & _legacyMask32;
      h3 = ((h3 ^ (byte ^ 0x5a)) * 0x9e3779b1) & _legacyMask32;
      h4 = ((h4 ^ ((byte << 1) | (i & 0x0f))) * 0x85ebca6b) & _legacyMask32;

      h1 ^= h2 >> 13;
      h2 ^= h3 << 7;
      h3 ^= h4 >> 11;
      h4 ^= h1 >> 5;
      h1 &= _legacyMask32;
      h2 &= _legacyMask32;
      h3 &= _legacyMask32;
      h4 &= _legacyMask32;
    }

    return [
      h1.toRadixString(16).padLeft(8, '0'),
      h2.toRadixString(16).padLeft(8, '0'),
      h3.toRadixString(16).padLeft(8, '0'),
      h4.toRadixString(16).padLeft(8, '0'),
    ].join();
  }

  Future<int> _restorePayload(
    Map<String, dynamic> payload,
    String authenticatedUserId, {
    bool allowLegacyChecksum = false,
  }) async {
    final payloadVersion =
        payload['payloadVersion'] ?? payload['formatVersion'];
    if (payloadVersion != _payloadVersion) {
      throw const FormatException('Unsupported backup payload version.');
    }
    final backupUserId = _validateUserId(payload['userId']?.toString() ?? '');
    if (backupUserId != authenticatedUserId) {
      throw const FormatException(
        'Backup belongs to a different authenticated user.',
      );
    }

    final entries = payload['entries'];
    final expectedChecksum = payload['checksum'];
    if (entries is! List || expectedChecksum is! String) {
      throw const FormatException('Backup missing entries or checksum.');
    }
    final checksumValid =
        ChecksumUtil.digestJson(entries) == expectedChecksum ||
        (allowLegacyChecksum && _legacyDigestJson(entries) == expectedChecksum);
    if (!checksumValid) {
      throw const FormatException(
        'Emergency backup checksum verification failed.',
      );
    }

    final rows = entries
        .map((entry) => _decodeOutboxEntry(entry, backupUserId))
        .toList();
    if (await _requireActiveUserId() != authenticatedUserId) {
      throw StateError('Active user changed while restoring the backup.');
    }
    return _db.runAtomicTransaction(() async {
      var restoredCount = 0;
      for (final row in rows) {
        final existing = await (_db.select(
          _db.pendingOutboxEntries,
        )..where((tbl) => tbl.id.equals(row.id))).getSingleOrNull();
        if (existing != null) {
          if (existing.userId != backupUserId) {
            throw StateError(
              'Outbox ID "${row.id}" is already owned by another user.',
            );
          }
          if (existing.entityType != row.entityType ||
              existing.operation != row.operation ||
              existing.priority != row.priority ||
              existing.payloadVersion != row.payloadVersion ||
              existing.payloadJson != row.payloadJson ||
              existing.localFilePathsJson != row.localFilePathsJson ||
              existing.createdAtMs != row.createdAtMs) {
            throw StateError(
              'Outbox ID "${row.id}" conflicts with existing local data.',
            );
          }
          continue;
        }

        await _db
            .into(_db.pendingOutboxEntries)
            .insert(
              PendingOutboxEntriesCompanion(
                id: Value(row.id),
                userId: Value(backupUserId),
                entityType: Value(row.entityType),
                operation: Value(row.operation),
                priority: Value(row.priority),
                payloadVersion: Value(row.payloadVersion),
                payloadJson: Value(row.payloadJson),
                localFilePathsJson: Value(row.localFilePathsJson),
                status: const Value(OutboxStatus.pending),
                retryCount: const Value(0),
                lastError: Value(row.lastError),
                createdAtMs: Value(row.createdAtMs),
                updatedAtMs: Value(DateTime.now().millisecondsSinceEpoch),
              ),
            );
        restoredCount++;
      }
      return restoredCount;
    });
  }

  _BackupOutboxEntry _decodeOutboxEntry(Object? value, String ownerId) {
    if (value is! Map) {
      throw const FormatException('Invalid outbox entry in backup.');
    }
    final map = Map<String, dynamic>.from(value);
    final id = map['id'];
    final userId = map['userId'];
    final entityType = map['entityType'];
    final operation = map['operation'];
    final priority = map['priority'];
    final payloadVersion = map['payloadVersion'];
    final payloadJson = map['payloadJson'];
    final localFilePathsJson = map['localFilePathsJson'];
    final createdAtMs = map['createdAtMs'];
    final lastError = map['lastError'];

    if (id is! String ||
        id.isEmpty ||
        userId != ownerId ||
        entityType is! String ||
        entityType.isEmpty ||
        operation is! String ||
        operation.isEmpty ||
        priority is! int ||
        priority < OutboxPriority.high ||
        priority > OutboxPriority.low ||
        payloadVersion is! int ||
        payloadVersion < 1 ||
        payloadJson is! String ||
        localFilePathsJson is! String ||
        createdAtMs is! int ||
        (lastError != null && lastError is! String)) {
      throw const FormatException('Invalid outbox entry fields in backup.');
    }

    try {
      jsonDecode(payloadJson);
      final paths = jsonDecode(localFilePathsJson);
      if (paths is! List || paths.any((path) => path is! String)) {
        throw const FormatException('Invalid attachment paths in backup.');
      }
    } on FormatException {
      throw const FormatException('Invalid JSON in outbox backup entry.');
    }

    return _BackupOutboxEntry(
      id: id,
      entityType: entityType,
      operation: operation,
      priority: priority,
      payloadVersion: payloadVersion,
      payloadJson: payloadJson,
      localFilePathsJson: localFilePathsJson,
      createdAtMs: createdAtMs,
      lastError: lastError as String?,
    );
  }

  Map<String, dynamic> _decodeMap(String json, String errorMessage) {
    final decoded = jsonDecode(json);
    if (decoded is! Map) throw FormatException(errorMessage);
    return Map<String, dynamic>.from(decoded);
  }

  List<int> _decodeBase64(Object? value, String errorMessage) {
    if (value is! String) throw FormatException(errorMessage);
    try {
      return base64Decode(value);
    } on FormatException {
      throw FormatException(errorMessage);
    }
  }

  String _validateUserId(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'Must not be empty.');
    }
    return userId;
  }

  Future<String> _requireActiveUserId() async {
    final userId = await _vault.getActiveUserId();
    if (userId == null) {
      throw StateError(
        'An authenticated user is required for backup operations.',
      );
    }
    return _validateUserId(userId);
  }

  void _validatePassphrase(String passphrase) {
    if (passphrase.trim().length < _minimumPassphraseLength) {
      throw ArgumentError.value(
        passphrase,
        'passphrase',
        'Must contain at least $_minimumPassphraseLength non-whitespace characters.',
      );
    }
    if (passphrase.length > 1024) {
      throw ArgumentError.value(passphrase, 'passphrase', 'Is too long.');
    }
  }
}

class _BackupOutboxEntry {
  final String id;
  final String entityType;
  final String operation;
  final int priority;
  final int payloadVersion;
  final String payloadJson;
  final String localFilePathsJson;
  final int createdAtMs;
  final String? lastError;

  const _BackupOutboxEntry({
    required this.id,
    required this.entityType,
    required this.operation,
    required this.priority,
    required this.payloadVersion,
    required this.payloadJson,
    required this.localFilePathsJson,
    required this.createdAtMs,
    required this.lastError,
  });
}
