import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/profile/domain/entities/user_profile.dart';

abstract class ProfileRepository {
  Future<Result<UserProfile>> getProfile(String uid);
  Stream<UserProfile?> watchProfile(String uid);
  Future<Result<void>> completeProfile({
    required int consentVersion,
    required String fullName,
    required String preferredLanguage,
    bool analyticsConsent = false,
  });
  Future<Result<void>> updateProfile({
    String? displayName,
    String? locale,
  });
  Future<Result<String>> requestDataExport();
  Future<Result<void>> deleteAccount({
    required String confirmation,
    String? reason,
  });
}
