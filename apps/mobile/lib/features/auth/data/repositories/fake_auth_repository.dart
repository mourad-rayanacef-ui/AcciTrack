import 'dart:async';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/auth/domain/entities/auth_user.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/shared/domain/user_role.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? initialUser}) : _currentUser = initialUser {
    _controller = StreamController<AuthUser?>.broadcast(
      onListen: () => _controller.add(_currentUser),
    );
  }

  AuthUser? _currentUser;
  String? _lastPhoneNumber;
  late final StreamController<AuthUser?> _controller;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> watchAuthState() => _controller.stream;

  void emitUser(AuthUser? user) {
    _currentUser = user;
    _controller.add(_currentUser);
  }

  @override
  Future<Result<String>> verifyPhoneNumber({
    required String phoneNumber,
    Duration timeout = const Duration(seconds: 60),
    int? forceResendingToken,
  }) async {
    if (phoneNumber.contains('0000000000')) {
      return const Err(
        ValidationFailure({'phone': 'Invalid phone number format'}),
      );
    }
    _lastPhoneNumber = phoneNumber;
    return const Ok('fake-verification-id-123456');
  }

  @override
  Future<Result<AuthUser>> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    if (smsCode == '000000') {
      return const Err(AuthFailure('invalid_verification_code'));
    }

    final user = AuthUser(
      uid: 'usr_driver_01',
      phone: _lastPhoneNumber ?? '+213550123456',
      displayName: 'Karim Benali',
      hasCompletedProfile: true,
      consentVersion: 1,
    );
    emitUser(user);
    return Ok(user);
  }

  @override
  Future<Result<AuthUser>> signInWithCompanyId({
    required String companyId,
    required String accessCode,
  }) async {
    final normalized = companyId.trim().toUpperCase();

    if (accessCode == 'wrong-code') {
      return const Err(AuthFailure('invalid_credentials'));
    }

    final role = switch (normalized) {
      final id when id.startsWith('ADJ') => UserRole.adjuster,
      final id when id.startsWith('ADM') => UserRole.admin,
      final id when id.startsWith('TOW') => UserRole.towDriver,
      _ => UserRole.driver,
    };

    final insurerId = switch (role) {
      UserRole.adjuster || UserRole.admin => 'ins_atlas',
      _ => null,
    };

    final user = AuthUser(
      uid: 'usr_${normalized.toLowerCase()}',
      email: '$normalized@id.accitrack.app',
      displayName: 'Staff $normalized',
      role: role,
      insurerId: insurerId,
      hasCompletedProfile: true,
      consentVersion: 1,
    );
    emitUser(user);
    return Ok(user);
  }

  @override
  Future<Result<void>> signOut() async {
    emitUser(null);
    return const Ok(null);
  }

  void dispose() {
    _controller.close();
  }
}
