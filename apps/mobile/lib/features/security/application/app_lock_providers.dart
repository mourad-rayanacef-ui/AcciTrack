import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/security/data/services/app_lock_storage.dart';
import 'package:mobile/features/security/domain/services/biometrics_service.dart';
import 'package:mobile/features/security/domain/services/flag_secure_service.dart';
import 'package:mobile/features/security/domain/services/pin_hasher.dart';
import 'package:mobile/features/security/domain/services/pin_validator.dart';

class AppLockState extends Equatable {
  const AppLockState({
    required this.hasPinSet,
    required this.isLocked,
    required this.biometricsEnabled,
    required this.canUseBiometrics,
    required this.failedAttempts,
    this.lockoutUntil,
  });

  final bool hasPinSet;
  final bool isLocked;
  final bool biometricsEnabled;
  final bool canUseBiometrics;
  final int failedAttempts;
  final DateTime? lockoutUntil;

  bool isLockedOut(DateTime now) {
    if (lockoutUntil == null) return false;
    return now.isBefore(lockoutUntil!);
  }

  int lockoutRemainingSeconds(DateTime now) {
    if (lockoutUntil == null) return 0;
    final diff = lockoutUntil!.difference(now).inSeconds;
    return diff > 0 ? diff : 0;
  }

  AppLockState copyWith({
    bool? hasPinSet,
    bool? isLocked,
    bool? biometricsEnabled,
    bool? canUseBiometrics,
    int? failedAttempts,
    DateTime? lockoutUntil,
    bool clearLockout = false,
  }) {
    return AppLockState(
      hasPinSet: hasPinSet ?? this.hasPinSet,
      isLocked: isLocked ?? this.isLocked,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      canUseBiometrics: canUseBiometrics ?? this.canUseBiometrics,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockoutUntil: clearLockout ? null : (lockoutUntil ?? this.lockoutUntil),
    );
  }

  @override
  List<Object?> get props => [
        hasPinSet,
        isLocked,
        biometricsEnabled,
        canUseBiometrics,
        failedAttempts,
        lockoutUntil,
      ];
}

class AppLockNotifier extends StateNotifier<AppLockState> {
  AppLockNotifier({
    required AppLockStorage storage,
    required BiometricsService biometricsService,
    required Clock clock,
    required Ref ref,
  })  : _storage = storage,
        _biometricsService = biometricsService,
        _clock = clock,
        _ref = ref,
        super(
          const AppLockState(
            hasPinSet: false,
            isLocked: false,
            biometricsEnabled: false,
            canUseBiometrics: false,
            failedAttempts: 0,
          ),
        ) {
    init();
  }

  final AppLockStorage _storage;
  final BiometricsService _biometricsService;
  final Clock _clock;
  final Ref _ref;
  DateTime? _backgroundedAt;

  Future<void> init() async {
    final hash = await _storage.readPinHash();
    final bioEnabled = await _storage.readBiometricsEnabled();
    final failedAttempts = await _storage.readFailedAttempts();
    final lockoutMs = await _storage.readLockoutUntilMs();
    final canBio = await _biometricsService.canAuthenticate();

    DateTime? lockoutUntil;
    if (lockoutMs > 0) {
      lockoutUntil = DateTime.fromMillisecondsSinceEpoch(lockoutMs);
    }

    final hasPin = hash != null && hash.isNotEmpty;
    state = AppLockState(
      hasPinSet: hasPin,
      isLocked: hasPin,
      biometricsEnabled: bioEnabled,
      canUseBiometrics: canBio,
      failedAttempts: failedAttempts,
      lockoutUntil: lockoutUntil,
    );
  }

  Future<Result<bool>> setupPin(
    String pin, {
    bool enableBiometrics = false,
  }) async {
    final validationError = PinValidator.validate(pin);
    if (validationError != null) {
      return Err(
        ValidationFailure({'pin': validationError}),
      );
    }

    final salt = PinHasher.generateSalt();
    final hash = PinHasher.hashPin(pin, salt);

    await _storage.savePinData(
      hash: hash,
      salt: salt,
      enableBiometrics: enableBiometrics,
    );

    final canBio = await _biometricsService.canAuthenticate();

    state = state.copyWith(
      hasPinSet: true,
      isLocked: false,
      biometricsEnabled: enableBiometrics,
      canUseBiometrics: canBio,
      failedAttempts: 0,
      clearLockout: true,
    );

    return const Ok(true);
  }

  Future<Result<bool>> verifyPin(String pin) async {
    final now = _clock.now();
    if (state.isLockedOut(now)) {
      return Err(
        LockoutFailure(state.lockoutRemainingSeconds(now)),
      );
    }

    final hash = await _storage.readPinHash();
    final salt = await _storage.readPinSalt();

    if (hash == null || salt == null) {
      state = state.copyWith(isLocked: false);
      return const Ok(true);
    }

    final matches = PinHasher.verifyPin(
      enteredPin: pin,
      salt: salt,
      storedHash: hash,
    );

    if (matches) {
      await _storage.resetFailedAttempts();
      state = state.copyWith(
        isLocked: false,
        failedAttempts: 0,
        clearLockout: true,
      );
      return const Ok(true);
    }

    final newFailed = state.failedAttempts + 1;
    DateTime? newLockoutUntil;

    if (newFailed == 3) {
      newLockoutUntil = now.add(const Duration(seconds: 30));
    } else if (newFailed == 4) {
      newLockoutUntil = now.add(const Duration(seconds: 120));
    } else if (newFailed >= 5) {
      newLockoutUntil = now.add(const Duration(seconds: 600));
    }

    final lockoutMs = newLockoutUntil?.millisecondsSinceEpoch ?? 0;
    await _storage.saveLockoutState(
      failedAttempts: newFailed,
      lockoutUntilMs: lockoutMs,
    );

    state = state.copyWith(
      failedAttempts: newFailed,
      lockoutUntil: newLockoutUntil,
      clearLockout: newLockoutUntil == null,
    );

    if (newLockoutUntil != null) {
      return Err(
        LockoutFailure(newLockoutUntil.difference(now).inSeconds),
      );
    }

    final attemptsLeft = 3 - newFailed;
    return Err(InvalidPinFailure(attemptsLeft));
  }

  Future<Result<bool>> unlockWithBiometrics({
    String reason = 'Authenticate to unlock AcciTrack',
  }) async {
    final now = _clock.now();
    if (state.isLockedOut(now)) {
      return Err(
        LockoutFailure(state.lockoutRemainingSeconds(now)),
      );
    }

    if (!state.canUseBiometrics || !state.biometricsEnabled) {
      return const Err(
        PermissionFailure(cause: 'Biometrics unavailable or disabled'),
      );
    }

    final success = await _biometricsService.authenticate(
      localizedReason: reason,
    );

    if (success) {
      await _storage.resetFailedAttempts();
      state = state.copyWith(
        isLocked: false,
        failedAttempts: 0,
        clearLockout: true,
      );
      return const Ok(true);
    }

    return const Err(
      AuthFailure('biometric_failed'),
    );
  }

  void lock() {
    if (state.hasPinSet) {
      state = state.copyWith(isLocked: true);
    }
  }

  // ignore: use_setters_to_change_properties
  void onAppBackgrounded(DateTime time) {
    _backgroundedAt ??= time;
  }

  void onAppResumed(DateTime time, int timeoutSeconds) {
    if (state.hasPinSet && _backgroundedAt != null) {
      final elapsedSec = time.difference(_backgroundedAt!).inSeconds;
      if (elapsedSec >= timeoutSeconds) {
        lock();
      }
    }
    _backgroundedAt = null;
  }

  Future<void> disablePin() async {
    await _storage.clearAll();
    state = state.copyWith(
      hasPinSet: false,
      isLocked: false,
      biometricsEnabled: false,
      failedAttempts: 0,
      clearLockout: true,
    );
  }

  Future<void> forgotPin() async {
    await _storage.clearAll();
    state = state.copyWith(
      hasPinSet: false,
      isLocked: false,
      biometricsEnabled: false,
      failedAttempts: 0,
      clearLockout: true,
    );
    await _ref.read(authFacadeProvider).signOut();
  }
}

final appLockStorageProvider = Provider<AppLockStorage>((ref) {
  return const AppLockStorage();
});

final biometricsServiceProvider = Provider<BiometricsService>((ref) {
  return BiometricsService();
});

final flagSecureServiceProvider = Provider<FlagSecureService>((ref) {
  return const FlagSecureService();
});

final appLockProvider =
    StateNotifierProvider<AppLockNotifier, AppLockState>((ref) {
  final storage = ref.watch(appLockStorageProvider);
  final bio = ref.watch(biometricsServiceProvider);
  final clock = ref.watch(clockProvider);
  return AppLockNotifier(
    storage: storage,
    biometricsService: bio,
    clock: clock,
    ref: ref,
  );
});

final appLockIsLockedProvider = Provider<bool>((ref) {
  return ref.watch(appLockProvider).isLocked;
});
