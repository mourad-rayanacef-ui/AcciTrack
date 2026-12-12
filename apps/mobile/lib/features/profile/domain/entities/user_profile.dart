import 'package:flutter/foundation.dart';

@immutable
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    this.phone,
    this.companyId,
    this.role = 'driver',
    this.locale = 'ar',
    this.consentVersion = 0,
    this.analyticsConsent = false,
    this.isCompleted = false,
  });

  final String uid;
  final String displayName;
  final String? phone;
  final String? companyId;
  final String role;
  final String locale;
  final int consentVersion;
  final bool analyticsConsent;
  final bool isCompleted;

  bool get hasAcceptedConsent => consentVersion > 0;
  bool get hasValidName => displayName.trim().length >= 2;

  UserProfile copyWith({
    String? uid,
    String? displayName,
    String? phone,
    String? companyId,
    String? role,
    String? locale,
    int? consentVersion,
    bool? analyticsConsent,
    bool? isCompleted,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      companyId: companyId ?? this.companyId,
      role: role ?? this.role,
      locale: locale ?? this.locale,
      consentVersion: consentVersion ?? this.consentVersion,
      analyticsConsent: analyticsConsent ?? this.analyticsConsent,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
