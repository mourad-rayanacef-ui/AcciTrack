import 'dart:async';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/rate_limit/cooldown_gate.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/dz_phone.dart';
import 'package:mobile/features/auth/domain/entities/auth_user.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthFacade {
  AuthFacade({
    required AuthRepository repository,
    CooldownGate? cooldownGate,
  })  : _repository = repository,
        _cooldownGate = cooldownGate ??
            CooldownGate(
              cooldown: const Duration(seconds: 60),
            );

  final AuthRepository _repository;
  final CooldownGate _cooldownGate;

  String? _phoneNumber;
  String? _verificationId;
  int _wrongCodeAttempts = 0;

  String? get currentPhone => _phoneNumber;
  String? get currentVerificationId => _verificationId;
  int get wrongCodeAttempts => _wrongCodeAttempts;
  bool get canResend => _cooldownGate.canAttempt;
  Duration get remainingCooldown => _cooldownGate.remainingCooldown;

  Future<Result<String>> sendVerificationCode(String rawPhoneNumber) async {
    final normalized = DzPhone.normalize(rawPhoneNumber);
    if (normalized == null) {
      return const Err(
        ValidationFailure({'phone': 'Invalid Algerian mobile number'}),
      );
    }

    if (!_cooldownGate.canAttempt) {
      return Err(RateLimitedFailure(_cooldownGate.remainingCooldown));
    }

    final result = await _repository.verifyPhoneNumber(
      phoneNumber: normalized,
    );

    return result.when(
      ok: (verId) {
        _cooldownGate.recordAttempt();
        _phoneNumber = normalized;
        _verificationId = verId;
        _wrongCodeAttempts = 0;
        return Ok(verId);
      },
      err: Err.new,
    );
  }

  Future<Result<AuthUser>> verifySmsCode(String smsCode) async {
    final verId = _verificationId;
    if (verId == null) {
      return const Err(AuthFailure('missing_verification_id'));
    }

    final result = await _repository.signInWithSmsCode(
      verificationId: verId,
      smsCode: smsCode.trim(),
    );

    return result.when(
      ok: (user) {
        _wrongCodeAttempts = 0;
        return Ok(user);
      },
      err: (failure) {
        _wrongCodeAttempts++;
        if (_wrongCodeAttempts >= 5) {

          _verificationId = null;
          return const Err(AuthFailure('too_many_wrong_codes'));
        }
        return Err(failure);
      },
    );
  }

  Future<Result<AuthUser>> signInWithCompanyId({
    required String companyId,
    required String accessCode,
  }) async {
    final trimmedId = companyId.trim();
    if (trimmedId.isEmpty || trimmedId.contains('@')) {
      return const Err(
        ValidationFailure({'companyId': 'Company ID must not contain @'}),
      );
    }

    if (accessCode.trim().isEmpty) {
      return const Err(
        ValidationFailure({'accessCode': 'Access code is required'}),
      );
    }

    return _repository.signInWithCompanyId(
      companyId: trimmedId,
      accessCode: accessCode.trim(),
    );
  }

  Future<Result<void>> signOut() async {
    _phoneNumber = null;
    _verificationId = null;
    _wrongCodeAttempts = 0;
    _cooldownGate.reset();
    return _repository.signOut();
  }
}
