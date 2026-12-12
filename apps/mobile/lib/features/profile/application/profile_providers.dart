import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/features/profile/data/repositories/fake_profile_repository.dart';
import 'package:mobile/features/profile/data/repositories/firebase_profile_repository.dart';
import 'package:mobile/features/profile/domain/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    return FakeProfileRepository();
  }
  return FirebaseProfileRepository();
});

class ConsentState {
  const ConsentState({
    this.agreedToTerms = false,
    this.analyticsConsent = false,
  });

  final bool agreedToTerms;
  final bool analyticsConsent;

  ConsentState copyWith({
    bool? agreedToTerms,
    bool? analyticsConsent,
  }) {
    return ConsentState(
      agreedToTerms: agreedToTerms ?? this.agreedToTerms,
      analyticsConsent: analyticsConsent ?? this.analyticsConsent,
    );
  }
}

final consentStateProvider =
    StateNotifierProvider<ConsentNotifier, ConsentState>((ref) {
  return ConsentNotifier();
});

class ConsentNotifier extends StateNotifier<ConsentState> {
  ConsentNotifier() : super(const ConsentState());

  void setAgreedToTerms({required bool agreed}) {
    state = state.copyWith(agreedToTerms: agreed);
  }

  void setAnalyticsConsent({required bool analytics}) {
    state = state.copyWith(analyticsConsent: analytics);
  }

  void reset() {
    state = const ConsentState();
  }
}
