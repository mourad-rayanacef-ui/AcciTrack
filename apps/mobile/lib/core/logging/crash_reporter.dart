import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:mobile/core/logging/pii_redactor.dart';

abstract interface class CrashReporter {
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  });

  Future<void> setCustomKey(String key, Object value);
  Future<void> setUserIdentifier(String identifier);
}

final class NoopCrashReporter implements CrashReporter {
  const NoopCrashReporter();

  @override
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  }) async {}

  @override
  Future<void> setCustomKey(String key, Object value) async {}

  @override
  Future<void> setUserIdentifier(String identifier) async {}
}

final class FirebaseCrashReporter implements CrashReporter {
  FirebaseCrashReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  }) async {
    final redactedReason =
        reason is String ? PiiRedactor.redact(reason) : reason;
    await _crashlytics.recordError(
      exception,
      stack,
      reason: redactedReason,
      information: information.map((e) {
        if (e is String) return PiiRedactor.redact(e);
        return e;
      }),
      fatal: fatal,
    );
  }

  @override
  Future<void> setCustomKey(String key, Object value) async {
    final safeValue =
        value is String ? PiiRedactor.redact(value) : value;
    await _crashlytics.setCustomKey(key, safeValue);
  }

  @override
  Future<void> setUserIdentifier(String identifier) async {
    await _crashlytics.setUserIdentifier(identifier);
  }
}
