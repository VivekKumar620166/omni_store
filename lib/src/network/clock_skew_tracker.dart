import '../config/offline_storage_config.dart';

/// Tracks UTC clock difference between the remote API server (`Date` header)
/// and the user's local device clock so offline timestamps and LWW conflicts
/// stay accurate even when device time is wrong.
class ClockSkewTracker {
  int _offsetMs = 0;
  DateTime Function() _localClock;

  ClockSkewTracker({DateTime Function()? localClock})
      : _localClock = localClock ?? DateTime.now;

  /// Exposed offset (`serverUtcMs - localUtcMs`).
  int get offsetMs => _offsetMs;

  /// Returns current UTC epoch milliseconds adjusted by observed server skew.
  int get correctedNowMs =>
      _localClock().toUtc().millisecondsSinceEpoch + _offsetMs;

  /// Parses an HTTP `Date` header (RFC 1123 or ISO-8601) without `dart:io`.
  void updateFromServerDateHeader(String? headerValue) {
    if (headerValue == null || headerValue.trim().isEmpty) return;
    final parsed = parseHttpOrIsoDate(headerValue.trim());
    if (parsed == null) return;
    final localUtcMs = _localClock().toUtc().millisecondsSinceEpoch;
    _offsetMs = parsed.toUtc().millisecondsSinceEpoch - localUtcMs;
  }

  /// Test helper to override clock source cleanly.
  void setLocalClockForTesting(DateTime Function() clock) {
    _localClock = clock;
  }

  static DateTime? parseHttpOrIsoDate(String raw) {
    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso.toUtc();

    // Parse RFC 1123 IMF-fixdate: e.g. "Thu, 03 Dec 2026 08:30:15 GMT"
    final match = RegExp(
      r'^(?:Mon|Tue|Wed|Thu|Fri|Sat|Sun),\s+'
      r'(\d{1,2})\s+'
      r'(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)\s+'
      r'(\d{4})\s+'
      r'(\d{2}):(\d{2}):(\d{2})\s+GMT$',
      caseSensitive: false,
    ).firstMatch(raw);

    if (match == null) return null;

    const months = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };

    final day = int.tryParse(match.group(1)!);
    final month = months[match.group(2)!.toLowerCase()];
    final year = int.tryParse(match.group(3)!);
    final hour = int.tryParse(match.group(4)!);
    final minute = int.tryParse(match.group(5)!);
    final second = int.tryParse(match.group(6)!);

    if (day == null ||
        month == null ||
        year == null ||
        hour == null ||
        minute == null ||
        second == null) {
      return null;
    }

    return DateTime.utc(year, month, day, hour, minute, second);
  }

  /// Computes bounded exponential retry delay (`2s, 4s, 8s, 16s...` capped at 60s).
  static Duration computeBackoff(int retryCount, [OfflineStorageConfig? cfg]) {
    final safeRetry = retryCount < 0 ? 0 : (retryCount > 5 ? 5 : retryCount);
    final seconds = 2 * (1 << safeRetry);
    return Duration(seconds: seconds > 60 ? 60 : seconds);
  }
}
