import 'dart:developer' as developer;

class Logger {
  const Logger._();

  static void info(String message, {Object? error, StackTrace? stackTrace}) {
    developer.log(message, error: error, stackTrace: stackTrace);
  }
}
