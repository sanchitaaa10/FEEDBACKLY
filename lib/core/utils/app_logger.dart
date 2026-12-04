import 'package:flutter/foundation.dart';

/// Privacy-safe logger that suppresses PII and skips verbose output in release.
abstract final class AppLogger {
  static void info(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[FEEDBACKLY][$tag] $message');
    }
  }

  static void error(String tag, String message, [Object? error]) {
    if (kDebugMode) {
      debugPrint('[FEEDBACKLY][$tag][ERROR] $message${error != null ? ' ($error)' : ''}');
    }
  }
}
