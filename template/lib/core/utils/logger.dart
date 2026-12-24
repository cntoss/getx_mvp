import 'package:flutter/foundation.dart';

/// Debug-only logging. Nothing is printed in release builds.
class Logger {
  const Logger._();

  static void info(String message) {
    if (kDebugMode) debugPrint('[info] $message');
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (!kDebugMode) return;
    debugPrint('[error] $message');
    if (error != null) debugPrint('$error');
    if (stackTrace != null) debugPrint('$stackTrace');
  }
}
