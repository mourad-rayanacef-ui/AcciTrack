import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppLockStorage {
  const AppLockStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _keyPinHash = 'accitrack_pin_hash';
  static const _keyPinSalt = 'accitrack_pin_salt';
  static const _keyBiometrics = 'accitrack_biometrics_enabled';
  static const _keyFailedAttempts = 'accitrack_failed_attempts';
  static const _keyLockoutUntilMs = 'accitrack_lockout_until_ms';

  Future<String?> readPinHash() => _storage.read(key: _keyPinHash);

  Future<String?> readPinSalt() => _storage.read(key: _keyPinSalt);

  Future<bool> readBiometricsEnabled() async {
    final val = await _storage.read(key: _keyBiometrics);
    return val == 'true';
  }

  Future<int> readFailedAttempts() async {
    final val = await _storage.read(key: _keyFailedAttempts);
    return int.tryParse(val ?? '') ?? 0;
  }

  Future<int> readLockoutUntilMs() async {
    final val = await _storage.read(key: _keyLockoutUntilMs);
    return int.tryParse(val ?? '') ?? 0;
  }

  Future<void> savePinData({
    required String hash,
    required String salt,
    bool enableBiometrics = false,
  }) async {
    await Future.wait([
      _storage.write(key: _keyPinHash, value: hash),
      _storage.write(key: _keyPinSalt, value: salt),
      _storage.write(
        key: _keyBiometrics,
        value: enableBiometrics ? 'true' : 'false',
      ),
      _storage.delete(key: _keyFailedAttempts),
      _storage.delete(key: _keyLockoutUntilMs),
    ]);
  }

  Future<void> saveBiometricsEnabled({required bool enabled}) async {
    await _storage.write(
      key: _keyBiometrics,
      value: enabled ? 'true' : 'false',
    );
  }

  Future<void> saveLockoutState({
    required int failedAttempts,
    required int lockoutUntilMs,
  }) async {
    await Future.wait([
      _storage.write(
        key: _keyFailedAttempts,
        value: failedAttempts.toString(),
      ),
      _storage.write(
        key: _keyLockoutUntilMs,
        value: lockoutUntilMs.toString(),
      ),
    ]);
  }

  Future<void> resetFailedAttempts() async {
    await Future.wait([
      _storage.delete(key: _keyFailedAttempts),
      _storage.delete(key: _keyLockoutUntilMs),
    ]);
  }

  Future<void> clearAll() async {
    await Future.wait([
      _storage.delete(key: _keyPinHash),
      _storage.delete(key: _keyPinSalt),
      _storage.delete(key: _keyBiometrics),
      _storage.delete(key: _keyFailedAttempts),
      _storage.delete(key: _keyLockoutUntilMs),
    ]);
  }
}
