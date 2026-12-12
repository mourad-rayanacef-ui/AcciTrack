import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/features/subscription/application/subscription_providers.dart';
import 'package:mobile/features/subscription/domain/entities/subscription_info.dart';

void main() {
  group('Subscription & Entitlement Matrix Tests', () {
    const statuses = SubscriptionStatus.values;
    const modes = ['off', 'soft', 'hard'];

    for (final mode in modes) {
      for (final status in statuses) {
        test('mode: $mode | status: ${status.name}', () {
          final sub = SubscriptionInfo(
            id: 'test_sub',
            planName: 'AcciTrack Driver Pro',
            status: status,
            validFrom: DateTime.now().subtract(const Duration(days: 10)),
            validUntil: DateTime.now().add(const Duration(days: 10)),
          );

          final container = ProviderContainer(
            overrides: [
              remoteConfigProvider.overrideWithValue(
                LocalRemoteConfigService(subscriptionEnforcement: mode),
              ),
              subscriptionProvider.overrideWithValue(sub),
            ],
          );
          addTearDown(container.dispose);

          // 1. Emergency is NEVER gated
          expect(
            container.read(featureEntitlementProvider('emergency')),
            isTrue,
            reason: 'Emergency must never be gated in any mode or status',
          );

          // 2. Storage, drafts, privacy are NEVER gated
          expect(container.read(featureEntitlementProvider('storage')), isTrue);
          expect(container.read(featureEntitlementProvider('drafts')), isTrue);
          expect(container.read(featureEntitlementProvider('privacy')), isTrue);

          // 3. Gated feature: claims
          final isClaimsEntitled =
              container.read(featureEntitlementProvider('claims'));

          if (mode == 'off' || mode == 'soft') {
            expect(
              isClaimsEntitled,
              isTrue,
              reason: 'Off and Soft modes allow feature access',
            );
          } else {
            // 'hard' mode: only active or grace with included feature
            final expected = (status == SubscriptionStatus.active ||
                    status == SubscriptionStatus.grace) &&
                sub.hasFeature('claims');
            expect(
              isClaimsEntitled,
              equals(expected),
              reason: 'Hard mode strictly requires active/grace status',
            );
          }
        });
      }
    }
  });
}
