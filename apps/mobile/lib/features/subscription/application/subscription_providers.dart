import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/subscription/data/repositories/fake_subscription_repository.dart';
import 'package:mobile/features/subscription/data/repositories/firebase_subscription_repository.dart';
import 'package:mobile/features/subscription/domain/entities/subscription_info.dart';
import 'package:mobile/features/subscription/domain/repositories/subscription_repository.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    return FakeSubscriptionRepository();
  }
  return FirebaseSubscriptionRepository();
});

final currentSubscriptionStreamProvider =
    StreamProvider<SubscriptionInfo>((ref) {
  final session = ref.watch(sessionProvider);
  if (!session.isAuthenticated || session.uid.isEmpty) {
    return Stream.value(SubscriptionInfo.none());
  }

  final repo = ref.watch(subscriptionRepositoryProvider);
  return repo.watchSubscription(session.uid);
});

final subscriptionProvider = Provider<SubscriptionInfo>((ref) {
  final asyncVal = ref.watch(currentSubscriptionStreamProvider);
  return asyncVal.valueOrNull ?? SubscriptionInfo.none();
});

final hasActiveSubscriptionProvider = Provider<bool>((ref) {
  final sub = ref.watch(subscriptionProvider);
  return sub.isActiveOrGrace;
});

final featureEntitlementProvider =
    Provider.family<bool, String>((ref, feature) {

  if (feature == 'emergency' ||
      feature == 'storage' ||
      feature == 'drafts' ||
      feature == 'view_claims' ||
      feature == 'consent' ||
      feature == 'privacy') {
    return true;
  }

  final remoteConfig = ref.watch(remoteConfigProvider);
  final enforcement = remoteConfig.subscriptionEnforcement;

  if (enforcement == 'off' || enforcement == 'soft') {
    return true;
  }

  final sub = ref.watch(subscriptionProvider);
  return sub.isActiveOrGrace && sub.hasFeature(feature);
});
