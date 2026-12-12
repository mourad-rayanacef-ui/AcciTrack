import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/core/routing/guards/route_guards.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/shared/domain/user_role.dart';

void main() {
  group('EntitlementGuard Route Guard Tests', () {
    const session = AuthSession(
      isAuthenticated: true,
      userId: 'user_123',
    );

    test('mode off or soft: never redirects /claims/new even if not active', () {
      const guard = EntitlementGuard();

      final ctxOff = RouteGuardContext(
        uri: Uri.parse('/claims/new'),
        session: session,
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(
          subscriptionEnforcement: 'off',
        ),
        hasActiveSubscription: false,
      );
      expect(guard.redirect(ctxOff), isNull);

      final ctxSoft = RouteGuardContext(
        uri: Uri.parse('/claims/new'),
        session: session,
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(),
        hasActiveSubscription: false,
      );
      expect(guard.redirect(ctxSoft), isNull);
    });

    test('mode hard with active subscription: allows /claims/new', () {
      const guard = EntitlementGuard();

      final ctx = RouteGuardContext(
        uri: Uri.parse('/claims/new'),
        session: session,
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(
          subscriptionEnforcement: 'hard',
        ),
      );
      expect(guard.redirect(ctx), isNull);
    });

    test('mode hard without active subscription: redirects /claims/new', () {
      const guard = EntitlementGuard();

      final ctx = RouteGuardContext(
        uri: Uri.parse('/claims/new'),
        session: session,
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(
          subscriptionEnforcement: 'hard',
        ),
        hasActiveSubscription: false,
      );
      expect(guard.redirect(ctx), equals('/settings/subscription'));
    });

    test(
        'mode hard without active subscription: NEVER blocks emergency, '
        'storage, drafts, viewing claims', () {
      const guard = EntitlementGuard();

      final nonGatedPaths = [
        '/emergency',
        '/storage',
        '/storage/photo_123',
        '/claims/draft/draft_456',
        '/claims/claim_789',
        '/settings',
        '/settings/privacy',
        '/subscription',
      ];

      for (final path in nonGatedPaths) {
        final ctx = RouteGuardContext(
          uri: Uri.parse(path),
          session: session,
          role: UserRole.driver,
          remoteConfig: const LocalRemoteConfigService(
            subscriptionEnforcement: 'hard',
          ),
          hasActiveSubscription: false,
        );
        expect(
          guard.redirect(ctx),
          isNull,
          reason: 'Path $path must never be gated by subscription',
        );
      }
    });
  });
}
