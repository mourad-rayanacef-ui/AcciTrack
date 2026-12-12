import 'dart:developer' as developer;
import 'package:mobile/core/logging/pii_redactor.dart';

abstract interface class AppLogger {
  void debug(String message, [Map<String, Object?>? metadata]);
  void info(String message, [Map<String, Object?>? metadata]);
  void warning(String message, [Object? error, StackTrace? stackTrace]);
  void error(String message, [Object? error, StackTrace? stackTrace]);
}

final class ConsoleAppLogger implements AppLogger {
  const ConsoleAppLogger();

  @override
  void debug(String message, [Map<String, Object?>? metadata]) {
    _log('DEBUG', message, metadata);
  }

  @override
  void info(String message, [Map<String, Object?>? metadata]) {
    _log('INFO', message, metadata);
  }

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) {
    _log('WARN', message, error != null ? {'error': error.toString()} : null);
  }

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    _log('ERROR', message, error != null ? {'error': error.toString()} : null);
  }

  void _log(String level, String message, Map<String, Object?>? metadata) {
    final sanitized = PiiRedactor.redact(message);
    final metaString = metadata != null ? ' $metadata' : '';
    developer.log(
      '[$level] $sanitized$metaString',
      name: 'AcciTrack',
    );
  }
}
