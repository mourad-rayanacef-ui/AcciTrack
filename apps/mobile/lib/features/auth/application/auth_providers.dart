import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/features/auth/application/auth_facade.dart';
import 'package:mobile/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:mobile/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:mobile/features/auth/domain/entities/auth_user.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/settings/application/settings_providers.dart';
import 'package:mobile/shared/domain/user_role.dart';

final class AuthChanged {
  const AuthChanged(this.user);
  final AuthUser? user;
}

final class SessionExpiredEvent {
  const SessionExpiredEvent();
}

final class AuthSession {
  const AuthSession({
    this.isAuthenticated = false,
    this.userId = 'usr_driver_01',
    this.displayName = 'Karim Benali',
    this.role = UserRole.driver,
    this.hasCompletedOnboarding = false,
    this.consentVersion = 1,
    this.hasCompletedProfile = true,
    this.insurerId,
    this.branchId,
  });

  final bool isAuthenticated;
  final String userId;
  final String displayName;
  final UserRole role;
  final bool hasCompletedOnboarding;
  final int consentVersion;
  final bool hasCompletedProfile;
  final String? insurerId;
  final String? branchId;

  String get uid => userId;

  AuthSession copyWith({
    bool? isAuthenticated,
    String? userId,
    String? displayName,
    UserRole? role,
    bool? hasCompletedOnboarding,
    int? consentVersion,
    bool? hasCompletedProfile,
    String? insurerId,
    String? branchId,
  }) {
    return AuthSession(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      consentVersion: consentVersion ?? this.consentVersion,
      hasCompletedProfile: hasCompletedProfile ?? this.hasCompletedProfile,
      insurerId: insurerId ?? this.insurerId,
      branchId: branchId ?? this.branchId,
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final env = ref.watch(appEnvProvider);
  if (env.useFakes) {
    return FakeAuthRepository();
  }
  return FirebaseAuthRepository(fb.FirebaseAuth.instance);
});

final authFacadeProvider = Provider<AuthFacade>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthFacade(repository: repo);
});

final sessionProvider =
    StateNotifierProvider<SessionNotifier, AuthSession>((ref) {
  return SessionNotifier(ref);
});

class SessionNotifier extends StateNotifier<AuthSession> {
  SessionNotifier(this._ref, [AuthSession initial = const AuthSession()])
      : super(initial) {
    _initAuthListener();
  }

  final Ref _ref;

  void _initAuthListener() {
    final repo = _ref.read(authRepositoryProvider);
    repo.watchAuthState().listen((user) {
      if (user != null) {
        state = state.copyWith(
          isAuthenticated: true,
          userId: user.uid,
          displayName: user.displayName ?? '',
          role: user.role,
          consentVersion: user.consentVersion,
          hasCompletedProfile: user.hasCompletedProfile,
          insurerId: user.insurerId,
          branchId: user.branchId,
        );
        _ref.read(currentRoleProvider.notifier).switchRole(user.role);
        _ref.read(eventBusProvider).fire(AuthChanged(user));
        unawaited(
          _ref.read(userProfileProvider.notifier).updateProfile(
                name: (user.displayName != null && user.displayName!.isNotEmpty)
                    ? user.displayName
                    : null,
                phone: (user.phone != null && user.phone!.isNotEmpty)
                    ? user.phone
                    : null,
              ),
        );
      } else if (state.isAuthenticated && !_ref.read(appEnvProvider).isProto) {
        _clearUserScopedCaches();
        state = const AuthSession();
        _ref.read(currentRoleProvider.notifier).switchRole(UserRole.driver);
        _ref.read(eventBusProvider).fire(const AuthChanged(null));
      }
    });
  }

  void completeOnboarding() {
    state = state.copyWith(hasCompletedOnboarding: true);
  }

  void updateProfile({
    String? displayName,
    int? consentVersion,
    bool? hasCompletedProfile,
  }) {
    state = state.copyWith(
      displayName: displayName,
      consentVersion: consentVersion,
      hasCompletedProfile: hasCompletedProfile,
    );
  }

  void signInAsDriver() {
    state = state.copyWith(
      isAuthenticated: true,
      role: UserRole.driver,
      userId: 'usr_driver_01',
      displayName: 'Karim Benali',
      hasCompletedOnboarding: true,
      hasCompletedProfile: true,
      consentVersion: 1,
    );
    final repo = _ref.read(authRepositoryProvider);
    if (repo is FakeAuthRepository) {
      repo.emitUser(
        const AuthUser(
          uid: 'usr_driver_01',
          displayName: 'Karim Benali',
          hasCompletedProfile: true,
          consentVersion: 1,
        ),
      );
    }
    _ref.read(currentRoleProvider.notifier).switchRole(UserRole.driver);
  }

  void signInAsStaff() {
    state = state.copyWith(
      isAuthenticated: true,
      role: UserRole.adjuster,
      userId: 'usr_adjuster_01',
      displayName: 'Samir Mansouri',
      hasCompletedOnboarding: true,
      hasCompletedProfile: true,
      consentVersion: 1,
    );
    final repo = _ref.read(authRepositoryProvider);
    if (repo is FakeAuthRepository) {
      repo.emitUser(
        const AuthUser(
          uid: 'usr_adjuster_01',
          displayName: 'Samir Mansouri',
          role: UserRole.adjuster,
          hasCompletedProfile: true,
          consentVersion: 1,
        ),
      );
    }
    _ref.read(currentRoleProvider.notifier).switchRole(UserRole.adjuster);
  }

  Future<void> signOut() async {
    await _ref.read(authFacadeProvider).signOut();
    await _clearUserScopedCaches();
    state = const AuthSession();
    _ref.read(currentRoleProvider.notifier).switchRole(UserRole.driver);
  }

  Future<void> _clearUserScopedCaches() async {
    _ref.read(ttlCacheProvider).clear();
    _ref.read(inFlightDeduperProvider).clear();
    await _ref.read(userProfileProvider.notifier).clearProfile();
  }

  Future<void> handleSessionExpired() async {
    await signOut();
    _ref.read(eventBusProvider).fire(const SessionExpiredEvent());
  }
}

final shouldSimulateBootstrapErrorProvider =
    StateProvider<bool>((ref) => false);

final bootstrapProvider = FutureProvider<bool>((ref) async {
  final shouldFail = ref.watch(shouldSimulateBootstrapErrorProvider);
  await Future<void>.delayed(const Duration(seconds: 3));
  if (shouldFail) {
    throw Exception('Simulated bootstrap network failure');
  }
  return true;
});

enum AppGateStatus { normal, updateRequired, maintenance }

final appGateProvider = StateProvider<AppGateStatus>((ref) {
  return AppGateStatus.normal;
});
