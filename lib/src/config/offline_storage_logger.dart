gimport 'package:flutter/foundation.dart';

/// Pluggable logger interface for offline storage components.
///
/// Pass custom callbacks (for example, wrapping your app's logger) or use
/// [OfflineStorageLogger.noop] / [OfflineStorageLogger.debug].
class OfflineStorageLogger {
  final void Function(String message, {Object? error, StackTrace? stackTrace})
      info;
  final void Function(String message, {Object? error, StackTrace? stackTrace})
      warning;
  final void Function(String message, {Object? error, StackTrace? stackTrace})
      error;
  final void Function(String message, {Object? error, StackTrace? stackTrace})
      debug;

  const OfflineStorageLogger({
    required this.info,
    required this.warning,
    required this.error,
    required this.debug,
  });

  /// Silent logger suitable for tests or production when logging is disabled.
  static const OfflineStorageLogger noop = OfflineStorageLogger(
    info: _noopLog,
    warning: _noopLog,
    error: _noopLog,
    debug: _noopLog,
  );

  /// Default logger that prints in debug builds via [debugPrint].
  static const OfflineStorageLogger debugDefault = OfflineStorageLogger(
    info: _debugLog,
    warning: _debugLog,
    error: _debugLog,
    debug: _debugLog,
  );

  /// Global default logger used when no instance-specific logger is provided.
  /// Apps can override this once during startup.
  static OfflineStorageLogger global = debugDefault;

  static void _noopLog(String message, {Object? error, StackTrace? stackTrace}) {}

  static void _debugLog(String message, {Object? error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      debugPrint(
        error != null ? '[OfflineStorage] $message ($error)' : '[OfflineStorage] $message',
      );
    }
  }
}
