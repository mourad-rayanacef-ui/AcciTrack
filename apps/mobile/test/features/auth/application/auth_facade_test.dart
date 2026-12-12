import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/rate_limit/cooldown_gate.dart';
import 'package:mobile/features/auth/application/auth_facade.dart';
import 'package:mobile/features/auth/data/repositories/fake_auth_repository.dart';

void main() {
  group('AuthFacade', () {
    late FakeAuthRepository repository;
    late AuthFacade facade;

    setUp(() {
      repository = FakeAuthRepository();
      facade = AuthFacade(
        repository: repository,
        cooldownGate: CooldownGate(
          cooldown: const Duration(seconds: 2),
        ),
      );
    });

    test('sendVerificationCode validates and normalizes Algerian phone',
        () async {
      final result = await facade.sendVerificationCode('0550 12 34 56');

      expect(result.isOk, isTrue);
      expect(facade.currentPhone, equals('+213550123456'));
      expect(facade.currentVerificationId, isNotNull);
      expect(facade.canResend, isFalse);
    });

    test('sendVerificationCode rejects invalid numbers', () async {
      final result = await facade.sendVerificationCode('12345');

      expect(result.isErr, isTrue);
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('sendVerificationCode enforces cooldown', () async {
      final first = await facade.sendVerificationCode('0550123456');
      expect(first.isOk, isTrue);

      final second = await facade.sendVerificationCode('0550123456');
      expect(second.isErr, isTrue);
      expect(second.failureOrNull, isA<RateLimitedFailure>());
    });

    test('verifySmsCode succeeds with valid code', () async {
      await facade.sendVerificationCode('0550123456');
      final result = await facade.verifySmsCode('123456');

      expect(result.isOk, isTrue);
      expect(facade.wrongCodeAttempts, equals(0));
    });

    test('verifySmsCode tracks wrong attempts and fails on 5th', () async {
      await facade.sendVerificationCode('0550123456');

      for (var i = 1; i <= 4; i++) {
        final res = await facade.verifySmsCode('000000');
        expect(res.isErr, isTrue);
        expect(facade.wrongCodeAttempts, equals(i));
      }

      // 5th failed attempt
      final fifth = await facade.verifySmsCode('000000');
      expect(fifth.isErr, isTrue);
      expect(fifth.failureOrNull, isA<AuthFailure>());
      expect(
        (fifth.failureOrNull! as AuthFailure).code,
        equals('too_many_wrong_codes'),
      );
      expect(facade.currentVerificationId, isNull);
    });
  });
}
