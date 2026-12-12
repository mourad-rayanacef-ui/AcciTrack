import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/features/security/domain/services/flag_secure_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.accitrack.mobile/flag_secure');

  group('FlagSecureService', () {
    late List<MethodCall> calls;

    setUp(() {
      calls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return true;
      });
    });

    tearDown(() {
      AppEnv.activeFlavor = 'proto';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('allows screenshots (sends secure: false) in proto flavor', () async {
      AppEnv.activeFlavor = 'proto';
      const service = FlagSecureService();

      await service.setSecure(secure: true);

      expect(calls, hasLength(1));
      expect(calls.single.method, 'setSecure');
      expect(calls.single.arguments, {'secure': false});
    });

    test('enforces FLAG_SECURE (sends secure: true) in dev flavor', () async {
      AppEnv.activeFlavor = 'dev';
      const service = FlagSecureService();

      await service.setSecure(secure: true);

      expect(calls, hasLength(1));
      expect(calls.single.method, 'setSecure');
      expect(calls.single.arguments, {'secure': true});
    });
  });
}
