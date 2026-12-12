import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/core/remote_config/remote_config_service.dart';
import 'package:mobile/core/routing/guards/route_guards.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/shared/domain/user_role.dart';

void main() {
  RouteGuardContext createContext({
    required String path,
    Map<String, String> queryParams = const {},
    AuthSession session = const AuthSession(),
    UserRole role = UserRole.driver,
    RemoteConfigService? remoteConfig,
    int currentVersionCode = 1,
    bool isAppLocked = false,
  }) {
    final uri = Uri(
      path: path,
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    return RouteGuardContext(
      uri: uri,
      session: session,
      role: role,
      remoteConfig: remoteConfig ?? const LocalRemoteConfigService(),
      currentVersionCode: currentVersionCode,
      isAppLocked: isAppLocked,
    );
  }

  group('Route Guards', () {
    group('MaintenanceGuard', () {
      const guard = MaintenanceGuard();

      test('redirects to /blocked?reason=maintenance when active', () {
        const rc = LocalRemoteConfigService(maintenanceMode: true);
        final ctx = createContext(path: '/home', remoteConfig: rc);

        expect(guard.redirect(ctx), equals('/blocked?reason=maintenance'));
      });

      test('allows /emergency even in maintenance mode', () {
        const rc = LocalRemoteConfigService(maintenanceMode: true);
        final ctx = createContext(path: '/emergency', remoteConfig: rc);

        expect(guard.redirect(ctx), isNull);
      });

      test('allows /blocked?reason=maintenance when already there', () {
        const rc = LocalRemoteConfigService(maintenanceMode: true);
        final ctx = createContext(
          path: '/blocked',
          queryParams: {'reason': 'maintenance'},
          remoteConfig: rc,
        );

        expect(guard.redirect(ctx), isNull);
      });

      test('clears maintenance block if maintenanceMode is false', () {
        const rc = LocalRemoteConfigService();
        final ctx = createContext(
          path: '/blocked',
          queryParams: {'reason': 'maintenance'},
          remoteConfig: rc,
        );

        expect(guard.redirect(ctx), equals('/'));
      });
    });

    group('ForceUpdateGuard', () {
      const guard = ForceUpdateGuard();

      test('redirects to /blocked?reason=update when version outdated', () {
        const rc = LocalRemoteConfigService(minVersion: 2);
        final ctx = createContext(
          path: '/home',
          remoteConfig: rc,
        );

        expect(guard.redirect(ctx), equals('/blocked?reason=update'));
      });

      test('allows /emergency when update is required', () {
        const rc = LocalRemoteConfigService(minVersion: 5);
        final ctx = createContext(
          path: '/emergency',
          remoteConfig: rc,
        );

        expect(guard.redirect(ctx), isNull);
      });

      test('does not redirect when version is up to date', () {
        const rc = LocalRemoteConfigService();
        final ctx = createContext(
          path: '/home',
          remoteConfig: rc,
        );

        expect(guard.redirect(ctx), isNull);
      });
    });

    group('AuthGuard', () {
      const guard = AuthGuard();

      test('allows public routes when unauthenticated', () {
        const publicPaths = [
          '/',
          '/onboarding',
          '/auth',
          '/auth/phone',
          '/auth/code',
          '/auth/company-id',
          '/emergency',
        ];
        for (final p in publicPaths) {
          final ctx = createContext(path: p);
          expect(guard.redirect(ctx), isNull, reason: 'Failed on $p');
        }
      });

      test('redirects protected route to /auth when unauthenticated', () {
        final ctx = createContext(path: '/home');

        expect(guard.redirect(ctx), equals('/auth'));
      });
    });

    group('ConsentGuard', () {
      const guard = ConsentGuard();

      test('redirects to /consent when consentVersion < privacyVersion', () {
        const auth = AuthSession(
          isAuthenticated: true,
          consentVersion: 0,
        );
        const rc = LocalRemoteConfigService();
        final ctx = createContext(
          path: '/home',
          session: auth,
          remoteConfig: rc,
        );

        expect(guard.redirect(ctx), equals('/consent'));
      });

      test('allows /consent when user needs consent', () {
        const auth = AuthSession(
          isAuthenticated: true,
          consentVersion: 0,
        );
        const rc = LocalRemoteConfigService();
        final ctx = createContext(
          path: '/consent',
          session: auth,
          remoteConfig: rc,
        );

        expect(guard.redirect(ctx), isNull);
      });

      test('redirects from /consent to /profile/setup once accepted', () {
        const auth = AuthSession(isAuthenticated: true);
        const rc = LocalRemoteConfigService();
        final ctx = createContext(
          path: '/consent',
          session: auth,
          remoteConfig: rc,
        );

        expect(guard.redirect(ctx), equals('/profile/setup'));
      });
    });

    group('ProfileGuard', () {
      const guard = ProfileGuard();

      test('redirects to /profile/setup when profile is incomplete', () {
        const auth = AuthSession(
          isAuthenticated: true,
          hasCompletedProfile: false,
          displayName: '',
        );
        final ctx = createContext(path: '/home', session: auth);

        expect(guard.redirect(ctx), equals('/profile/setup'));
      });

      test('redirects from /profile/setup to role home when complete', () {
        const auth = AuthSession(
          isAuthenticated: true,
        );
        final ctx = createContext(
          path: '/profile/setup',
          session: auth,
        );

        expect(guard.redirect(ctx), equals('/home'));
      });
    });

    group('RoleShellGuard', () {
      const guard = RoleShellGuard();

      test('redirects entry paths to role home', () {
        const auth = AuthSession(
          isAuthenticated: true,
        );

        final driverCtx = createContext(
          path: '/auth',
          session: auth,
        );
        expect(guard.redirect(driverCtx), equals('/home'));

        final adjusterCtx = createContext(
          path: '/auth',
          session: auth,
          role: UserRole.adjuster,
        );
        expect(guard.redirect(adjusterCtx), equals('/staff/queue'));

        final towCtx = createContext(
          path: '/auth',
          session: auth,
          role: UserRole.towDriver,
        );
        expect(guard.redirect(towCtx), equals('/tow-op/jobs'));
      });

      test('prevents cross-role access', () {
        const auth = AuthSession(
          isAuthenticated: true,
        );

        final driverAccessingStaff = createContext(
          path: '/staff/queue',
          session: auth,
        );
        expect(guard.redirect(driverAccessingStaff), equals('/home'));
      });
    });

    group('RouteGuardChain', () {
      const chain = RouteGuardChain();

      test('maintenance halts before auth', () {
        const rc = LocalRemoteConfigService(maintenanceMode: true);
        final ctx = createContext(
          path: '/home',
          remoteConfig: rc,
        );

        expect(chain.evaluate(ctx), equals('/blocked?reason=maintenance'));
      });

      test('forceUpdate halts before auth', () {
        const rc = LocalRemoteConfigService(minVersion: 3);
        final ctx = createContext(
          path: '/home',
          remoteConfig: rc,
        );

        expect(chain.evaluate(ctx), equals('/blocked?reason=update'));
      });
    });
  });
}
