import 'package:mobile/core/remote_config/remote_config_service.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/shared/domain/user_role.dart';

final class RouteGuardContext {
  const RouteGuardContext({
    required this.uri,
    required this.session,
    required this.role,
    required this.remoteConfig,
    this.currentVersionCode = 1,
    this.isAppLocked = false,
    this.hasActiveSubscription = true,
  });

  final Uri uri;
  final AuthSession session;
  final UserRole role;
  final RemoteConfigService remoteConfig;
  final int currentVersionCode;
  final bool isAppLocked;
  final bool hasActiveSubscription;

  String get path => uri.path;
  Map<String, String> get queryParameters => uri.queryParameters;
}

abstract interface class RouteGuard {
  String? redirect(RouteGuardContext context);
}

final class MaintenanceGuard implements RouteGuard {
  const MaintenanceGuard();

  @override
  String? redirect(RouteGuardContext context) {
    final isMaintenance = context.remoteConfig.maintenanceMode;
    final path = context.path;

    if (isMaintenance) {

      if (path == '/emergency') return null;

      final reason = context.queryParameters['reason'];
      if (path == '/blocked' && reason == 'maintenance') return null;

      return '/blocked?reason=maintenance';
    }

    if (path == '/blocked' &&
        context.queryParameters['reason'] == 'maintenance') {
      return '/';
    }

    return null;
  }
}

final class ForceUpdateGuard implements RouteGuard {
  const ForceUpdateGuard();

  @override
  String? redirect(RouteGuardContext context) {
    final isOutdated =
        context.remoteConfig.minVersion > context.currentVersionCode;
    final path = context.path;

    if (isOutdated) {
      if (path == '/emergency') return null;

      final reason = context.queryParameters['reason'];
      if (path == '/blocked' && reason == 'update') return null;

      return '/blocked?reason=update';
    }

    if (path == '/blocked' && context.queryParameters['reason'] == 'update') {
      return '/';
    }

    return null;
  }
}

final class AuthGuard implements RouteGuard {
  const AuthGuard();

  static const _publicRoutes = {
    '/',
    '/onboarding',
    '/auth',
    '/auth/phone',
    '/auth/code',
    '/auth/company-id',
    '/blocked',
    '/emergency',
  };

  @override
  String? redirect(RouteGuardContext context) {
    final isAuth = context.session.isAuthenticated;
    final path = context.path;

    if (!isAuth) {
      if (_publicRoutes.contains(path)) return null;
      return '/auth';
    }

    return null;
  }
}

final class ConsentGuard implements RouteGuard {
  const ConsentGuard();

  @override
  String? redirect(RouteGuardContext context) {
    if (!context.session.isAuthenticated) return null;

    final path = context.path;
    if (path == '/emergency' || path == '/blocked') return null;

    final privacyVersion = context.remoteConfig.privacyVersion;
    final userConsentVersion = context.session.consentVersion;

    final needsConsent = userConsentVersion < privacyVersion;

    if (needsConsent) {
      if (path == '/consent') return null;
      return '/consent';
    }

    if (path == '/consent') {
      return '/profile/setup';
    }

    return null;
  }
}

final class ProfileGuard implements RouteGuard {
  const ProfileGuard();

  @override
  String? redirect(RouteGuardContext context) {
    if (!context.session.isAuthenticated) return null;

    final path = context.path;
    if (path == '/emergency' || path == '/blocked' || path == '/consent') {
      return null;
    }

    final isProfileComplete = context.session.hasCompletedProfile &&
        context.session.displayName.trim().length >= 2;

    if (!isProfileComplete) {
      if (path == '/profile/setup') return null;
      return '/profile/setup';
    }

    if (path == '/profile/setup') {
      return _roleHome(context.role);
    }

    return null;
  }

  static String _roleHome(UserRole role) {
    return switch (role) {
      UserRole.driver => '/home',
      UserRole.adjuster => '/staff/queue',
      UserRole.towDriver => '/tow-op/jobs',
      UserRole.admin || UserRole.platformAdmin => '/admin/stats',
    };
  }
}

final class AppLockGuard implements RouteGuard {
  const AppLockGuard();

  static const _exemptFromLock = {
    '/',
    '/onboarding',
    '/auth',
    '/auth/phone',
    '/auth/code',
    '/auth/company-id',
    '/blocked',
    '/emergency',
    '/consent',
    '/profile/setup',
    '/lock',
    '/lock/setup',
  };

  @override
  String? redirect(RouteGuardContext context) {
    final needsLock = !_exemptFromLock.contains(context.path);
    if (context.session.isAuthenticated &&
        context.isAppLocked &&
        needsLock) {
      final encodedPath = Uri.encodeComponent(context.uri.toString());
      return '/lock?from=$encodedPath';
    }
    if (context.session.isAuthenticated &&
        !context.isAppLocked &&
        context.path == '/lock') {
      final from = context.uri.queryParameters['from'];
      if (from != null && from.isNotEmpty) {
        return from;
      }
      return '/home';
    }
    return null;
  }
}

final class RoleShellGuard implements RouteGuard {
  const RoleShellGuard();

  @override
  String? redirect(RouteGuardContext context) {
    if (!context.session.isAuthenticated) return null;

    final path = context.path;
    final role = context.role;

    if (path == '/' || path == '/auth' || path == '/onboarding') {
      return switch (role) {
        UserRole.driver => '/home',
        UserRole.adjuster => '/staff/queue',
        UserRole.towDriver => '/tow-op/jobs',
        UserRole.admin || UserRole.platformAdmin => '/admin/stats',
      };
    }

    if (role == UserRole.driver) {
      if (path.startsWith('/staff') ||
          path.startsWith('/tow-op') ||
          path.startsWith('/admin')) {
        return '/home';
      }
    } else if (role == UserRole.adjuster) {
      if (path.startsWith('/tow-op') || path.startsWith('/admin')) {
        return '/staff/queue';
      }
    } else if (role == UserRole.towDriver) {
      if (path.startsWith('/staff') || path.startsWith('/admin')) {
        return '/tow-op/jobs';
      }
    }

    return null;
  }
}

final class EntitlementGuard implements RouteGuard {
  const EntitlementGuard();

  @override
  String? redirect(RouteGuardContext context) {
    if (!context.session.isAuthenticated) return null;

    final enforcement = context.remoteConfig.subscriptionEnforcement;
    if (enforcement != 'hard') return null;

    final path = context.path;

    if (path == '/emergency' ||
        path == '/camera' ||
        path.startsWith('/storage') ||
        path.startsWith('/claims/draft/') ||
        path.startsWith('/settings') ||
        path == '/claims' ||
        (path.startsWith('/claims/') && !path.startsWith('/claims/new'))) {
      return null;
    }

    if (!context.hasActiveSubscription && path == '/claims/new') {
      return '/settings/subscription';
    }

    return null;
  }
}

final class RouteGuardChain {
  const RouteGuardChain([
    this.guards = const [
      MaintenanceGuard(),
      ForceUpdateGuard(),
      AuthGuard(),
      ConsentGuard(),
      ProfileGuard(),
      AppLockGuard(),
      RoleShellGuard(),
      EntitlementGuard(),
    ],
  ]);

  final List<RouteGuard> guards;

  String? evaluate(RouteGuardContext context) {
    for (final guard in guards) {
      final target = guard.redirect(context);
      if (target != null) return target;
    }
    return null;
  }
}
