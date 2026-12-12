import 'dart:async';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/profile/domain/entities/user_profile.dart';
import 'package:mobile/features/profile/domain/repositories/profile_repository.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({UserProfile? initialProfile}) {
    if (initialProfile != null) {
      _profiles[initialProfile.uid] = initialProfile;
      _controller.add(initialProfile);
    }
  }

  final Map<String, UserProfile> _profiles = {};
  final _controller = StreamController<UserProfile?>.broadcast();

  void emitProfile(UserProfile? profile) {
    if (profile != null) {
      _profiles[profile.uid] = profile;
    }
    _controller.add(profile);
  }

  @override
  Future<Result<UserProfile>> getProfile(String uid) async {
    final profile = _profiles[uid];
    if (profile != null) {
      return Ok(profile);
    }
    return Ok(UserProfile(uid: uid, displayName: ''));
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _controller.stream;
  }

  @override
  Future<Result<void>> completeProfile({
    required int consentVersion,
    required String fullName,
    required String preferredLanguage,
    bool analyticsConsent = false,
  }) async {
    final profile = UserProfile(
      uid: 'current_user',
      displayName: fullName,
      locale: preferredLanguage,
      consentVersion: consentVersion,
      analyticsConsent: analyticsConsent,
      isCompleted: true,
    );
    _profiles[profile.uid] = profile;
    _controller.add(profile);
    return const Ok(null);
  }

  @override
  Future<Result<void>> updateProfile({
    String? displayName,
    String? locale,
  }) async {
    final current = _profiles['current_user'] ??
        const UserProfile(uid: 'current_user', displayName: '');
    final updated = current.copyWith(
      displayName: displayName ?? current.displayName,
      locale: locale ?? current.locale,
    );
    _profiles[updated.uid] = updated;
    _controller.add(updated);
    return const Ok(null);
  }

  @override
  Future<Result<String>> requestDataExport() async {
    return const Ok('job_export_proto_123');
  }

  @override
  Future<Result<void>> deleteAccount({
    required String confirmation,
    String? reason,
  }) async {
    _profiles.remove('current_user');
    _controller.add(null);
    return const Ok(null);
  }
}
