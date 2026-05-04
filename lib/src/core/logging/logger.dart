import 'package:flutter/foundation.dart';

abstract class AppLogger {
  void info(String message);
  void warn(String message);
  void error(String message, [Object? error, StackTrace? stackTrace]);

  factory AppLogger.debug() => _DebugLogger();
  factory AppLogger.noop() => _NoopLogger();
}

class _DebugLogger implements AppLogger {
  @override
  void info(String message) {
    debugPrint('[INFO] $message');
  }

  @override
  void warn(String message) {
    debugPrint('[WARN] $message');
  }

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    debugPrint('[ERROR] $message');
    if (error != null) {
      debugPrint('error: $error');
    }
    if (stackTrace != null) {
      debugPrint('stack: $stackTrace');
    }
  }
}

class _NoopLogger implements AppLogger {
  @override
  void info(String message) {}

  @override
  void warn(String message) {}

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) {}
}
