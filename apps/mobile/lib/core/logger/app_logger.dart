import 'package:flutter/foundation.dart';

/// The project logger. Debug builds only; never pass tokens, passwords or health
/// details to it.
abstract final class AppLogger {
  static void info(String message) => _log('INFO', message);

  static void warn(String message, [Object? error]) =>
      _log('WARN', error == null ? message : '$message: $error');

  static void error(String message, Object error, [StackTrace? stack]) {
    _log('ERROR', '$message: $error');
    if (stack != null && kDebugMode) {
      debugPrintStack(stackTrace: stack, maxFrames: 8);
    }
  }

  static void _log(String level, String message) {
    if (kDebugMode) debugPrint('[CareMind][$level] $message');
  }
}
