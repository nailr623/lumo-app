import 'package:logger/logger.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';

class LumoLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
    ),
  );

  static void debug(String message) => _logger.d(message);
  static void info(String message) => _logger.i(message);
  static void warning(String message) => _logger.w(message);
  static void error(String message, [dynamic error, StackTrace? stack]) =>
      _logger.e(message, error: error, stackTrace: stack);
}

class ErrorReporter {
  static void initialize() {
    FlutterError.onError = (FlutterErrorDetails details) {
      report(details.exception, details.stack);
    };
  }

  static Future<void> report(dynamic error, StackTrace? stack) async {
    LumoLogger.error("GLOBAL_EXCEPTION_CAUGHT", error, stack);

    // Placeholder for future Crashlytics integration
    LumoLogger.warning("Would report to Crashlytics: $error");
  }
}
