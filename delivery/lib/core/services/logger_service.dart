import 'dart:developer' as developer;

class Logger {
  static void debug(String message, {String tag = 'DEBUG'}) {
    developer.log(message, name: tag, level: 0);
  }

  static void info(String message, {String tag = 'INFO'}) {
    developer.log(message, name: tag, level: 800);
  }

  static void warning(String message, {String tag = 'WARN', Object? error, StackTrace? stackTrace}) {
    developer.log(message, name: tag, level: 900, error: error, stackTrace: stackTrace);
  }

  static void error(String message, {String tag = 'ERROR', Object? error, StackTrace? stackTrace}) {
    developer.log(message, name: tag, level: 1000, error: error, stackTrace: stackTrace);
  }
}
