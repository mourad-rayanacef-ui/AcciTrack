import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/auth/domain/entities/auth_user.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> watchAuthState();
  AuthUser? get currentUser;

  Future<Result<String>> verifyPhoneNumber({
    required String phoneNumber,
    Duration timeout = const Duration(seconds: 60),
    int? forceResendingToken,
  });

  Future<Result<AuthUser>> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  });

  Future<Result<AuthUser>> signInWithCompanyId({
    required String companyId,
    required String accessCode,
  });

  Future<Result<void>> signOut();
}
