import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/notifications/push_gateway.dart';
import 'package:mobile/core/routing/guards/route_guards.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/core/routing/role_shell_scaffold.dart';
import 'package:mobile/core/widgets/design_gallery_screen.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/auth/presentation/screens/ac01_splash_screen.dart';
import 'package:mobile/features/auth/presentation/screens/ac02_language_intro_screen.dart';
import 'package:mobile/features/auth/presentation/screens/ac03_login_choice_screen.dart';
import 'package:mobile/features/auth/presentation/screens/ac04_phone_screen.dart';
import 'package:mobile/features/auth/presentation/screens/ac05_code_screen.dart';
import 'package:mobile/features/auth/presentation/screens/ac06_company_id_screen.dart';
import 'package:mobile/features/auth/presentation/screens/ac11_update_required_screen.dart';
import 'package:mobile/features/camera/presentation/screens/dr13_camera_screen.dart';
import 'package:mobile/features/claims/presentation/screens/dr05_claims_screen.dart';
import 'package:mobile/features/claims/presentation/screens/dr06_claim_detail_screen.dart';
import 'package:mobile/features/claims/presentation/screens/dr07_add_documents_screen.dart';
import 'package:mobile/features/claims/presentation/screens/dr08_info_request_screen.dart';
import 'package:mobile/features/claims/presentation/screens/dr09_office_visit_screen.dart';
import 'package:mobile/features/claims/presentation/screens/dr10_claim_chat_screen.dart';
import 'package:mobile/features/claims/presentation/screens/pp01_claim_form_sheet.dart';
import 'package:mobile/features/home/presentation/screens/dr01_home_screen.dart';
import 'package:mobile/features/home/presentation/screens/dr02_emergency_screen.dart';
import 'package:mobile/features/location/presentation/screens/dr14_location_picker_screen.dart';
import 'package:mobile/features/notifications/presentation/screens/dr15_notifications_screen.dart';
import 'package:mobile/features/profile/presentation/screens/ac07_consent_screen.dart';
import 'package:mobile/features/profile/presentation/screens/ac08_profile_setup_screen.dart';
import 'package:mobile/features/security/application/app_lock_providers.dart';
import 'package:mobile/features/security/presentation/screens/ac09_lock_setup_screen.dart';
import 'package:mobile/features/security/presentation/screens/ac10_unlock_screen.dart';
import 'package:mobile/features/settings/presentation/screens/dr16_settings_screen.dart';
import 'package:mobile/features/settings/presentation/screens/dr17_edit_profile_screen.dart';
import 'package:mobile/features/settings/presentation/screens/dr18_privacy_screen.dart';
import 'package:mobile/features/settings/presentation/screens/dr19_help_screen.dart';
import 'package:mobile/features/staff/presentation/screens/ad01_queue_screen.dart';
import 'package:mobile/features/staff/presentation/screens/ad02_case_review_screen.dart';
import 'package:mobile/features/staff/presentation/screens/ad03_photo_viewer_screen.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/presentation/screens/dr11_storage_screen.dart';
import 'package:mobile/features/storage/presentation/screens/dr12_storage_item_screen.dart';
import 'package:mobile/features/storage/presentation/widgets/pp03_pick_storage_sheet.dart';
import 'package:mobile/features/subscription/application/subscription_providers.dart';
import 'package:mobile/features/subscription/presentation/screens/ac12_subscription_screen.dart';
import 'package:mobile/features/vehicles/presentation/screens/dr03_vehicles_screen.dart';
import 'package:mobile/shared/domain/user_role.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    ref.listen(sessionProvider, (_, __) => notifyListeners());
    ref.listen(appLockProvider, (_, __) => notifyListeners());
    ref.listen(currentRoleProvider, (_, __) => notifyListeners());
    ref.listen(hasActiveSubscriptionProvider, (_, __) => notifyListeners());
  }
}

final routerRefreshNotifierProvider = Provider<RouterRefreshNotifier>((ref) {
  return RouterRefreshNotifier(ref);
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final role = ref.read(currentRoleProvider);
  final session = ref.read(sessionProvider);
  final refreshNotifier = ref.watch(routerRefreshNotifierProvider);

  Widget placeholder(String name) => Center(
        child: Text(
          name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      );

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: refreshNotifier,
    initialLocation: session.isAuthenticated
        ? switch (role) {
            UserRole.driver => '/home',
            UserRole.adjuster => '/staff/queue',
            UserRole.towDriver => '/tow-op/jobs',
            UserRole.admin => '/admin/stats',
            UserRole.platformAdmin => '/admin/stats',
          }
        : '/',
    redirect: (context, state) {
      final rawUri = state.uri;
      final normalizedPath = rawUri.scheme == 'accitrack'
          ? normalizeNotificationDeepLink(rawUri.toString())
          : null;
      final effectiveUri = normalizedPath != null
          ? Uri.parse(normalizedPath)
          : rawUri;

      final remoteConfig = ref.read(remoteConfigProvider);
      final isAppLocked = ref.read(appLockIsLockedProvider);
      final hasActiveSubscription = ref.read(hasActiveSubscriptionProvider);
      final guardCtx = RouteGuardContext(
        uri: effectiveUri,
        session: ref.read(sessionProvider),
        role: ref.read(currentRoleProvider),
        remoteConfig: remoteConfig,
        isAppLocked: isAppLocked,
        hasActiveSubscription: hasActiveSubscription,
      );
      final redirected = const RouteGuardChain().evaluate(guardCtx);
      if (redirected != null) return redirected;
      return normalizedPath;
    },
    routes: [
      GoRoute(
        path: '/lock',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const Ac10UnlockScreen(),
      ),
      GoRoute(
        path: '/lock/setup',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const Ac09LockSetupScreen(),
      ),

      GoRoute(
        path: '/',
        builder: (context, state) => const Ac01SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const Ac02LanguageIntroScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const Ac03LoginChoiceScreen(),
        routes: [
          GoRoute(
            path: 'phone',
            builder: (context, state) => const Ac04PhoneScreen(),
          ),
          GoRoute(
            path: 'code',
            builder: (context, state) => const Ac05CodeScreen(),
          ),
          GoRoute(
            path: 'company-id',
            builder: (context, state) => const Ac06CompanyIdScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/blocked',
        builder: (context, state) => const Ac11UpdateRequiredScreen(),
      ),
      GoRoute(
        path: '/consent',
        builder: (context, state) => const Ac07ConsentScreen(),
      ),
      GoRoute(
        path: '/profile/setup',
        builder: (context, state) => const Ac08ProfileSetupScreen(),
      ),

      ShellRoute(
        builder: (context, state, child) => RoleShellScaffold(child: child),
        routes: [

          GoRoute(
            path: '/home',
            builder: (context, state) => const Dr01HomeScreen(),
          ),
          GoRoute(
            path: '/claims',
            builder: (context, state) => const Dr05ClaimsScreen(),
            routes: [
              GoRoute(
                path: 'new',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => Pp01ClaimFormSheet(
                  sceneId: state.uri.queryParameters['sceneId'],
                ),
              ),
              GoRoute(
                path: 'draft/:draftId',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => Pp01ClaimFormSheet(
                  draftId: state.pathParameters['draftId'],
                ),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => Dr06ClaimDetailScreen(
                  claimId: state.pathParameters['id']!,
                ),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (context, state) => Dr07AddDocumentsScreen(
                      claimId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'add-documents',
                    builder: (context, state) => Dr07AddDocumentsScreen(
                      claimId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'respond',
                    builder: (context, state) => Dr08InfoRequestScreen(
                      claimId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'info-request',
                    builder: (context, state) => Dr08InfoRequestScreen(
                      claimId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'visit',
                    builder: (context, state) => Dr09OfficeVisitScreen(
                      claimId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'office-visit',
                    builder: (context, state) => Dr09OfficeVisitScreen(
                      claimId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'chat',
                    builder: (context, state) => Dr10ClaimChatScreen(
                      claimId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/emergency',
            builder: (context, state) => const Dr02EmergencyScreen(),
          ),
          GoRoute(
            path: '/storage',
            builder: (context, state) => const Dr11StorageScreen(),
            routes: [
              GoRoute(
                path: 'pick',
                parentNavigatorKey: rootNavigatorKey,
                pageBuilder: (context, state) {
                  final typeParam = state.uri.queryParameters['type'];
                  final slot = state.uri.queryParameters['slot'] ??
                      'Additional documents';
                  final type = EvidenceType.values.firstWhere(
                    (t) => t.value == typeParam,
                    orElse: () => EvidenceType.document,
                  );
                  return CustomTransitionPage<List<String>?>(
                    key: state.pageKey,
                    opaque: false,
                    barrierDismissible: true,
                    barrierColor: Colors.black54,
                    transitionsBuilder: (_, animation, __, child) =>
                        FadeTransition(opacity: animation, child: child),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Material(
                        type: MaterialType.transparency,
                        child: Pp03PickStorageSheet(
                          slotName: slot,
                          initialType: type,
                        ),
                      ),
                    ),
                  );
                },
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => Dr12StorageItemScreen(
                  itemId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const Dr15NotificationsScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const Dr16SettingsScreen(),
            routes: [
              GoRoute(
                path: 'profile',
                builder: (context, state) => const Dr17EditProfileScreen(),
              ),
              GoRoute(
                path: 'privacy',
                builder: (context, state) => const Dr18PrivacyScreen(),
              ),
              GoRoute(
                path: 'help',
                builder: (context, state) => const Dr19HelpScreen(),
              ),
              GoRoute(
                path: 'subscription',
                builder: (context, state) => const Ac12SubscriptionScreen(),
              ),
              GoRoute(
                path: 'vehicles',
                builder: (context, state) => const Dr03VehiclesScreen(),
              ),
            ],
          ),

          GoRoute(
            path: '/staff/queue',
            builder: (context, state) => const Ad01QueueScreen(),
          ),
          GoRoute(
            path: '/staff/claims/:id',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => Ad02CaseReviewScreen(
              claimId: state.pathParameters['id']!,
              readOnly: state.uri.queryParameters['readOnly'] == '1',
            ),
            routes: [
              GoRoute(
                path: 'photos/:eid',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => Ad03PhotoViewerScreen(
                  claimId: state.pathParameters['id']!,
                  initialEvidenceId: state.pathParameters['eid']!,
                  readOnly: state.uri.queryParameters['readOnly'] == '1',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/staff/inbox',
            builder: (context, state) => placeholder('AD-04 Chat Inbox'),
          ),
          GoRoute(
            path: '/staff/settings',
            builder: (context, state) => placeholder('Staff Settings'),
          ),

          GoRoute(
            path: '/tow-op/jobs',
            builder: (context, state) => placeholder('TD-01 Jobs'),
          ),
          GoRoute(
            path: '/tow-op/history',
            builder: (context, state) => placeholder('TD-03 Job History'),
          ),
          GoRoute(
            path: '/tow-op/settings',
            builder: (context, state) => placeholder('Tow Settings'),
          ),

          GoRoute(
            path: '/admin/stats',
            builder: (context, state) => placeholder('ADM-01 Statistics'),
          ),
          GoRoute(
            path: '/admin/cases',
            builder: (context, state) => placeholder('ADM-02 Cases'),
          ),
          GoRoute(
            path: '/admin/settings',
            builder: (context, state) => placeholder('Admin Settings'),
          ),
        ],
      ),

      GoRoute(
        path: '/camera',
        builder: (context, state) {
          final modeStr = state.uri.queryParameters['type'];
          final isSceneSession = state.uri.queryParameters['scene'] == '1';
          final initialMode = modeStr == null || modeStr.isEmpty
              ? EvidenceType.plate
              : EvidenceType.fromValue(modeStr);
          return Dr13CameraScreen(
            initialMode: initialMode,
            isSceneSession: isSceneSession,
          );
        },
      ),
      GoRoute(
        path: '/gallery',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const DesignGalleryScreen(),
      ),
      GoRoute(
        path: '/location-picker',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra is Map
              ? Map<String, dynamic>.from(state.extra! as Map)
              : const <String, dynamic>{};
          final lat = (extra['lat'] as num?)?.toDouble() ??
              double.tryParse(state.uri.queryParameters['lat'] ?? '') ??
              36.7538;
          final lng = (extra['lng'] as num?)?.toDouble() ??
              double.tryParse(state.uri.queryParameters['lng'] ?? '') ??
              3.0588;
          final address = extra['address']?.toString() ??
              state.uri.queryParameters['address'] ??
              'Rue Didouche Mourad, Algiers Centre';
          return Dr14LocationPickerScreen(
            initialLat: lat,
            initialLng: lng,
            initialAddress: address,
          );
        },
      ),
    ],
  );
});
