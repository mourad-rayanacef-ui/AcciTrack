import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';

void main() {
  group('AppEnv', () {
    test('proto disables both device features and remote firebase backend', () {
      const env = AppEnv('proto');
      expect(env.isProto, isTrue);
      expect(env.useDeviceFeatures, isFalse);
      expect(env.useFirebaseBackend, isFalse);
      expect(env.useFakes, isTrue);
    });

    test(
      'dev without USE_FIREBASE or EMULATOR_HOST enables device features only',
      () {
      const env = AppEnv('dev');
      expect(env.isDev, isTrue);
      expect(env.useDeviceFeatures, isTrue);
      expect(env.useFirebaseBackend, isFalse);
      expect(env.useFakes, isTrue);
    });
  });
}
