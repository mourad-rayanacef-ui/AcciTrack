import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/settings/domain/entities/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kProfileNameKey = 'user_profile_name';
const _kProfilePhoneKey = 'user_profile_phone';
const _kProfileWilayaKey = 'user_profile_wilaya';
const _kProfileLicenceKey = 'user_profile_licence';

class ProfileNotifier extends StateNotifier<UserProfile> {
  ProfileNotifier()
      : super(
          const UserProfile(
            name: 'Amine Belkacem',
            phone: '+213 555 12 34 56',
            wilaya: "16 - Alger (Sidi M'Hamed)",
            licenceNumber: 'DZ-2015-0987123',
          ),
        ) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString(_kProfileNameKey);
      final savedPhone = prefs.getString(_kProfilePhoneKey);
      final savedWilaya = prefs.getString(_kProfileWilayaKey);
      final savedLicence = prefs.getString(_kProfileLicenceKey);

      String? fbName;
      String? fbPhone;
      try {
        final fbUser = fb.FirebaseAuth.instance.currentUser;
        fbName = fbUser?.displayName?.trim();
        fbPhone = fbUser?.phoneNumber?.trim();
      } catch (_) {}

      final name = (savedName != null && savedName.isNotEmpty)
          ? savedName
          : ((fbName != null && fbName.isNotEmpty) ? fbName : state.name);

      final phone = (savedPhone != null && savedPhone.isNotEmpty)
          ? savedPhone
          : ((fbPhone != null && fbPhone.isNotEmpty) ? fbPhone : state.phone);

      state = state.copyWith(
        name: name,
        phone: phone,
        wilaya: savedWilaya ?? state.wilaya,
        licenceNumber: savedLicence ?? state.licenceNumber,
      );
    } catch (_) {}
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? wilaya,
    String? licenceNumber,
  }) async {
    state = state.copyWith(
      name: name,
      phone: phone,
      wilaya: wilaya,
      licenceNumber: licenceNumber,
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      if (name != null && name.isNotEmpty) {
        await prefs.setString(_kProfileNameKey, name);
      }
      if (phone != null && phone.isNotEmpty) {
        await prefs.setString(_kProfilePhoneKey, phone);
      }
      if (wilaya != null && wilaya.isNotEmpty) {
        await prefs.setString(_kProfileWilayaKey, wilaya);
      }
      if (licenceNumber != null && licenceNumber.isNotEmpty) {
        await prefs.setString(_kProfileLicenceKey, licenceNumber);
      }
    } catch (_) {}
  }

  Future<void> clearProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kProfileNameKey);
      await prefs.remove(_kProfilePhoneKey);
      await prefs.remove(_kProfileWilayaKey);
      await prefs.remove(_kProfileLicenceKey);
    } catch (_) {}
    if (mounted) {
      state = const UserProfile(
        name: '',
        phone: '',
        wilaya: '',
        licenceNumber: '',
      );
    }
  }
}

final userProfileProvider =
    StateNotifierProvider<ProfileNotifier, UserProfile>((ref) {
  return ProfileNotifier();
});

final appPinLockEnabledProvider = StateProvider<bool>((ref) => false);
final lockAfterMinutesProvider = StateProvider<int>((ref) => 1);
final uploadOnWifiOnlyProvider = StateProvider<bool>((ref) => false);
final anonymousStatsProvider = StateProvider<bool>((ref) => false);
