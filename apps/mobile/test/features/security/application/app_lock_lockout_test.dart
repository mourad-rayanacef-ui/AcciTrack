import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/security/application/app_lock_providers.dart';
import 'package:mobile/features/security/data/services/app_lock_storage.dart';
import 'package:mobile/features/security/domain/services/biometrics_service.dart';

class FakeAppLockStorage extends AppLockStorage {
  FakeAppLockStorage() : super();

  final Map<String, String> _data = {};

  @override
  Future<String?> readPinHash() async => _data['hash'];

  @override
  Future<String?> readPinSalt() async => _data['salt'];

  @override
  Future<bool> readBiometricsEnabled() async => _data['bio'] == 'true';

  @override
  Future<int> readFailedAttempts() async =>
      int.tryParse(_data['failed'] ?? '') ?? 0;

  @override
  Future<int> readLockoutUntilMs() async =>
      int.tryParse(_data['lockout'] ?? '') ?? 0;

  @override
  Future<void> savePinData({
    required String hash,
    required String salt,
    bool enableBiometrics = false,
  }) async {
    _data['hash'] = hash;
    _data['salt'] = salt;
    _data['bio'] = enableBiometrics ? 'true' : 'false';
    _data.remove('failed');
    _data.remove('lockout');
  }

  @override
  Future<void> saveLockoutState({
    required int failedAttempts,
    required int lockoutUntilMs,
  }) async {
    _data['failed'] = failedAttempts.toString();
    _data['lockout'] = lockoutUntilMs.toString();
  }

  @override
  Future<void> resetFailedAttempts() async {
    _data.remove('failed');
    _data.remove('lockout');
  }

  @override
  Future<void> clearAll() async {
    _data.clear();
  }
}

class FakeBiometricsService extends BiometricsService {
  FakeBiometricsService({this.canAuth = true, this.authSuccess = true});

  final bool canAuth;
  final bool authSuccess;

  @override
  Future<bool> canAuthenticate() async => canAuth;

  @override
  Future<bool> authenticate({required String localizedReason}) async =>
      authSuccess;
}

void main() {
  group('AppLockNotifier Escalating Lockout & Lifecycle', () {
    late FakeAppLockStorage storage;
    late FakeBiometricsService biometrics;
    late TestClock clock;
    late ProviderContainer container;

    setUp(() {
      storage = FakeAppLockStorage();
      biometrics = FakeBiometricsService();
      clock = TestClock(DateTime(2026, 11, 27, 10));
      container = ProviderContainer();
    });

    tearDown(() => container.dispose());

    AppLockNotifier buildNotifier() {
      final ref = container.read(Provider((ref) => ref));
      return AppLockNotifier(
        storage: storage,
        biometricsService: biometrics,
        clock: clock,
        ref: ref,
      );
    }

    test('setupPin sets up valid PIN and clears lockout', () async {
      final notifier = buildNotifier();
      final res = await notifier.setupPin('9482');

      expect(res.isOk, isTrue);
      expect(notifier.state.hasPinSet, isTrue);
      expect(notifier.state.isLocked, isFalse);
    });

    test('rejects trivial PIN during setup', () async {
      final notifier = buildNotifier();
      final res = await notifier.setupPin('1234');

      expect(res.isErr, isTrue);
      expect(notifier.state.hasPinSet, isFalse);
    });

    test(
        'escalating lockout schedule: 30s at attempt 3, '
        '2m at attempt 4, 10m at attempt 5', () async {
      final notifier = buildNotifier();
      await notifier.setupPin('9482');

      // Attempt 1: wrong PIN -> 2 attempts remaining, no lockout
      var res = await notifier.verifyPin('0001');
      expect(res.isErr, isTrue);
      expect(res.failureOrNull, isA<InvalidPinFailure>());
      expect(
        (res.failureOrNull! as InvalidPinFailure).attemptsRemaining,
        equals(2),
      );
      expect(notifier.state.isLockedOut(clock.now()), isFalse);

      // Attempt 2: wrong PIN -> 1 attempt remaining, no lockout
      res = await notifier.verifyPin('0002');
      expect(res.isErr, isTrue);
      expect(
        (res.failureOrNull! as InvalidPinFailure).attemptsRemaining,
        equals(1),
      );
      expect(notifier.state.isLockedOut(clock.now()), isFalse);

      // Attempt 3: wrong PIN -> triggers 30-second lockout!
      res = await notifier.verifyPin('0003');
      expect(res.isErr, isTrue);
      expect(res.failureOrNull, isA<LockoutFailure>());
      expect(
        (res.failureOrNull! as LockoutFailure).remainingSeconds,
        equals(30),
      );
      expect(notifier.state.isLockedOut(clock.now()), isTrue);

      // Subsequent attempt while locked out is rejected with remaining time
      clock.advance(const Duration(seconds: 10));
      res = await notifier.verifyPin('9482');
      expect(res.isErr, isTrue);
      expect(
        (res.failureOrNull! as LockoutFailure).remainingSeconds,
        equals(20),
      );

      // Advance past 30s lockout
      clock.advance(const Duration(seconds: 21));
      expect(notifier.state.isLockedOut(clock.now()), isFalse);

      // Attempt 4: wrong PIN -> triggers 120-second (2 min) lockout!
      res = await notifier.verifyPin('0004');
      expect(res.isErr, isTrue);
      expect(
        (res.failureOrNull! as LockoutFailure).remainingSeconds,
        equals(120),
      );
      expect(notifier.state.isLockedOut(clock.now()), isTrue);

      // Advance past 120s lockout
      clock.advance(const Duration(seconds: 121));
      expect(notifier.state.isLockedOut(clock.now()), isFalse);

      // Attempt 5: wrong PIN -> triggers 600-second (10 min) lockout!
      res = await notifier.verifyPin('0005');
      expect(res.isErr, isTrue);
      expect(
        (res.failureOrNull! as LockoutFailure).remainingSeconds,
        equals(600),
      );

      // Advance past 600s lockout and enter correct PIN ->
      // resets failed attempts
      clock.advance(const Duration(seconds: 601));
      res = await notifier.verifyPin('9482');
      expect(res.isOk, isTrue);
      expect(notifier.state.failedAttempts, equals(0));
      expect(notifier.state.isLocked, isFalse);
    });

    test(
        'background timeout: does not lock before 60s, locks after 60s',
        () async {
      final notifier = buildNotifier();
      await notifier.setupPin('9482');
      expect(notifier.state.isLocked, isFalse);

      // Background app at T0
      final t0 = clock.now();
      notifier.onAppBackgrounded(t0);

      // Resume after 30s -> remains unlocked
      final t30 = t0.add(const Duration(seconds: 30));
      notifier.onAppResumed(t30, 60);
      expect(notifier.state.isLocked, isFalse);

      // Background again at T30
      notifier.onAppBackgrounded(t30);

      // Resume after 65s -> locked!
      final t95 = t30.add(const Duration(seconds: 65));
      notifier.onAppResumed(t95, 60);
      expect(notifier.state.isLocked, isTrue);
    });
  });
}
