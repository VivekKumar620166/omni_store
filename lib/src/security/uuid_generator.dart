import 'dart:math';

/// Cross-platform RFC 4122 v4 UUID generator backed by [Random.secure].
///
/// Works on Mobile, Desktop, and Web without extra dependencies.
abstract final class UuidGenerator {
  static final Random _secureRandom = Random.secure();

  /// Generates a random lowercase UUID v4 string (`8-4-4-4-12`).
  static String v4() {
    final bytes = List<int>.generate(16, (_) => _secureRandom.nextInt(256));
    // Set version bits to 0100 (UUID v4) and variant bits to 10xx (RFC 4122).
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) {
        buffer.write('-');
      }
      buffer.write(bytes[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
