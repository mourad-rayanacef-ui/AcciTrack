import 'package:mobile/features/subscription/domain/entities/subscription_info.dart';

abstract interface class SubscriptionRepository {
  Stream<SubscriptionInfo> watchSubscription(String uid);
  Future<SubscriptionInfo> getSubscription(String uid);
}
