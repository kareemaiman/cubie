import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// Logging severity levels
enum LogLevel { debug, info, warning, error }

/// Centralized Logger Utility for the Rubik's Cube Visual Solver application.
/// Provides formatted console and developer.log output with timestamps, tags, and stack traces.
class AppLogger {
  static const String _defaultTag = 'RubiksSolver';

  /// Log a DEBUG message
  static void debug(String message, {String tag = _defaultTag}) {
    _log(LogLevel.debug, message, tag: tag);
  }

  /// Log an INFO message
  static void info(String message, {String tag = _defaultTag}) {
    _log(LogLevel.info, message, tag: tag);
  }

  /// Log a WARNING message
  static void warning(String message, {String tag = _defaultTag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.warning, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  /// Log an ERROR message with optional exception and stack trace
  static void error(
    String message, {
    String tag = _defaultTag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(LogLevel.error, message, tag: tag, error: error, stackTrace: stackTrace);
  }

  static void _log(
    LogLevel level,
    String message, {
    required String tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final timeStr = DateTime.now().toIso8601String().substring(11, 23);
    final levelStr = level.name.toUpperCase().padRight(7);
    final formattedMessage = '[$timeStr][$levelStr][$tag] $message';

    if (kDebugMode) {
      debugPrint(formattedMessage);
      if (error != null) {
        debugPrint('  Exception Details: $error');
      }
      if (stackTrace != null) {
        debugPrint('  Stack Trace:\n$stackTrace');
      }
    }

    // Also send to System Developer Log
    developer.log(
      message,
      time: DateTime.now(),
      name: tag,
      level: _levelToInt(level),
      error: error,
      stackTrace: stackTrace,
    );
  }

  static int _levelToInt(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 500;
      case LogLevel.info:
        return 800;
      case LogLevel.warning:
        return 900;
      case LogLevel.error:
        return 1000;
    }
  }
}
