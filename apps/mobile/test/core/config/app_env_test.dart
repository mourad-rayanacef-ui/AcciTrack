import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';

void main() {
  group('AppEnv', () {
    test('defaults to proto flavor', () {
      const env = AppEnv();
      expect(AppEnv.flavor, 'proto');
      expect(env.useFakes, isTrue);
      expect(env.isProto, isTrue);
      expect(env.isProd, isFalse);
    });
  });
}
