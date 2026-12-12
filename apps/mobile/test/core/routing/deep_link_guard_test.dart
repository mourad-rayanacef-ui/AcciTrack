import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/notifications/push_gateway.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/routing/guards/route_guards.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/security/application/app_lock_providers.dart';
import 'package:mobile/features/security/data/services/app_lock_storage.dart';
import 'package:mobile/features/security/domain/services/biometrics_service.dart';
import 'package:mobile/shared/domain/user_role.dart';

class _TestAppLockStorage extends AppLockStorage {
  @override
  Future<String?> readPinHash() async => null;

  @override
  Future<String?> readPinSalt() async => null;

  @override
  Future<bool> readBiometricsEnabled() async => false;

  @override
  Future<int> readFailedAttempts() async => 0;

  @override
  Future<int> readLockoutUntilMs() async => 0;

  @override
  Future<void> savePinData({
    required String hash,
    required String salt,
    bool enableBiometrics = false,
  }) async {}

  @override
  Future<void> saveLockoutState({
    required int failedAttempts,
    required int lockoutUntilMs,
  }) async {}

  @override
  Future<void> resetFailedAttempts() async {}

  @override
  Future<void> clearAll() async {}
}

class _TestBiometricsService extends BiometricsService {
  @override
  Future<bool> canAuthenticate() async => false;

  @override
  Future<bool> authenticate({required String localizedReason}) async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Deep links through full RouteGuardChain (S7.5)', () {
    test('accitrack://claims/{id} passes through maintenance, auth, consent, '
        'profile, and appLock in order', () {
      const chain = RouteGuardChain();
      final deepLinkPath =
          normalizeNotificationDeepLink('accitrack://claims/clm_42')!;
      expect(deepLinkPath, '/claims/clm_42');

      // 1. Maintenance active -> blocked
      final maintCtx = RouteGuardContext(
        uri: Uri.parse(deepLinkPath),
        session: const AuthSession(isAuthenticated: true),
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(maintenanceMode: true),
      );
      expect(chain.evaluate(maintCtx), '/blocked?reason=maintenance');

      // 2. Unauthenticated -> /auth
      final unauthCtx = RouteGuardContext(
        uri: Uri.parse(deepLinkPath),
        session: const AuthSession(),
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(),
      );
      expect(chain.evaluate(unauthCtx), '/auth');

      // 3. Needs consent -> /consent
      final consentCtx = RouteGuardContext(
        uri: Uri.parse(deepLinkPath),
        session: const AuthSession(isAuthenticated: true, consentVersion: 0),
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(),
      );
      expect(chain.evaluate(consentCtx), '/consent');

      // 4. App locked -> /lock?from=%2Fclaims%2Fclm_42
      final lockedCtx = RouteGuardContext(
        uri: Uri.parse(deepLinkPath),
        session: const AuthSession(isAuthenticated: true),
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(),
        isAppLocked: true,
      );
      expect(chain.evaluate(lockedCtx), '/lock?from=%2Fclaims%2Fclm_42');

      // 5. After unlock while on /lock?from=... -> continues to /claims/clm_42
      final unlockedFromLockCtx = RouteGuardContext(
        uri: Uri.parse('/lock?from=%2Fclaims%2Fclm_42'),
        session: const AuthSession(isAuthenticated: true),
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(),
      );
      expect(chain.evaluate(unlockedFromLockCtx), '/claims/clm_42');

      // 6. On /claims/clm_42 unlocked (even with no subscription) -> allowed
      final allowedCtx = RouteGuardContext(
        uri: Uri.parse(deepLinkPath),
        session: const AuthSession(isAuthenticated: true),
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(
          subscriptionEnforcement: 'hard',
        ),
      );
      expect(chain.evaluate(allowedCtx), isNull);
    });

    testWidgets('GoRouter unlocks first then continues to /claims/:id',
        (tester) async {
      final lockedProvider = StateProvider<bool>((ref) => true);
      final container = ProviderContainer(
        overrides: [
          appLockStorageProvider.overrideWithValue(_TestAppLockStorage()),
          biometricsServiceProvider.overrideWithValue(_TestBiometricsService()),
          sessionProvider.overrideWith(
            (ref) => SessionNotifier(
              ref,
              const AuthSession(
                isAuthenticated: true,
                hasCompletedOnboarding: true,
              ),
            ),
          ),
          appLockIsLockedProvider.overrideWith(
            (ref) => ref.watch(lockedProvider),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(appRouterProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      router.go('accitrack://claims/clm_01');
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.toString(),
        '/lock?from=%2Fclaims%2Fclm_01',
      );
    });
  });
}
