import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Deterministic canonical JSON + SHA-256 helper for row comparison.
///
/// Unlike Dart's `Object.hashCode`, output is identical across app restarts,
/// platforms (Mobile, Desktop, Web), and unordered JSON map keys.
abstract final class ChecksumUtil {
  /// Encodes [value] into a canonical JSON string with sorted map keys.
  static String canonicalJson(Object? value) {
    return jsonEncode(_normalize(value));
  }

  /// Computes a deterministic SHA-256 hex digest for [payload].
  static String digestJson(Object? payload) {
    return digestString(canonicalJson(payload));
  }

  /// Computes a deterministic SHA-256 hex digest for [input].
  static String digestString(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  static Object? _normalize(Object? value) {
    if (value is Map) {
      final entries = value.entries.toList()
        ..sort((a, b) => a.key.toString().compareTo(b.key.toString()));
      final sorted = <String, Object?>{};
      for (final entry in entries) {
        sorted[entry.key.toString()] = _normalize(entry.value);
      }
      return sorted;
    }
    if (value is List) {
      return value.map(_normalize).toList();
    }
    return value;
  }
}
