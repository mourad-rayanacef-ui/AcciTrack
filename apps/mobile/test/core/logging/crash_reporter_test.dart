import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/firebase_bootstrap.dart';
import 'package:mobile/core/logging/crash_reporter.dart';

void main() {
  group('CrashReporter', () {
    test('NoopCrashReporter completes safely without reporting', () async {
      const reporter = NoopCrashReporter();

      await expectLater(
        reporter.recordError(Exception('Test'), StackTrace.empty),
        completes,
      );
      await expectLater(
        reporter.setCustomKey('test_key', 'test_val'),
        completes,
      );
      await expectLater(
        reporter.setUserIdentifier('user_123'),
        completes,
      );
    });

    test(
      'initFirebaseForFlavor for proto flavor is completely Firebase-free',
      () async {
        final result = await initFirebaseForFlavor('proto');

        expect(result.crashReporter, isA<NoopCrashReporter>());
        expect(result.remoteConfigService.maintenanceMode, isFalse);
      },
    );
  });
}
