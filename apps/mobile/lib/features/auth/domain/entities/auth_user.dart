import 'package:equatable/equatable.dart';
import 'package:mobile/shared/domain/user_role.dart';

final class AuthUser extends Equatable {
  const AuthUser({
    required this.uid,
    this.phone,
    this.email,
    this.displayName,
    this.role = UserRole.driver,
    this.hasCompletedProfile = false,
    this.consentVersion = 0,
    this.insurerId,
    this.branchId,
    this.token,
  });

  final String uid;
  final String? phone;
  final String? email;
  final String? displayName;
  final UserRole role;
  final bool hasCompletedProfile;
  final int consentVersion;
  final String? insurerId;
  final String? branchId;
  final String? token;

  AuthUser copyWith({
    String? uid,
    String? phone,
    String? email,
    String? displayName,
    UserRole? role,
    bool? hasCompletedProfile,
    int? consentVersion,
    String? insurerId,
    String? branchId,
    String? token,
  }) {
    return AuthUser(
      uid: uid ?? this.uid,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      hasCompletedProfile: hasCompletedProfile ?? this.hasCompletedProfile,
      consentVersion: consentVersion ?? this.consentVersion,
      insurerId: insurerId ?? this.insurerId,
      branchId: branchId ?? this.branchId,
      token: token ?? this.token,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        phone,
        email,
        displayName,
        role,
        hasCompletedProfile,
        consentVersion,
        insurerId,
        branchId,
        token,
      ];
}
