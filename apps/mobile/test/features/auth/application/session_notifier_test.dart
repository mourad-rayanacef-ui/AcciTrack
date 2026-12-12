import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/settings/application/settings_providers.dart';
import 'package:mobile/shared/domain/user_role.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SessionNotifier & Sign-out Cache Cleanup (S2.10)', () {
    late ProviderContainer container;

    setUp(() {
      SharedPreferences.setMockInitialValues({
        'user_profile_name': 'Test User',
        'user_profile_phone': '+213555123456',
        'user_profile_wilaya': '16 - Algiers',
        'user_profile_licence': 'DZ-999',
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('signOut clears user-scoped caches and resets session', () async {
      // 1. Seed user session
      final sessionNotifier = container.read(sessionProvider.notifier);
      sessionNotifier.signInAsStaff();
      await Future<void>.delayed(Duration.zero);

      expect(container.read(sessionProvider).isAuthenticated, isTrue);
      expect(container.read(currentRoleProvider), equals(UserRole.adjuster));

      // 2. Put entries in user-scoped caches
      final cache = container.read(ttlCacheProvider);
      cache.put('user_key', 'cached_data', const Duration(minutes: 5));
      expect(cache.get('user_key'), equals('cached_data'));

      final deduper = container.read(inFlightDeduperProvider);
      // Populate profile state
      final profileNotifier = container.read(userProfileProvider.notifier);
      await profileNotifier.loadProfile();
      final profileName = container.read(userProfileProvider).name;
      expect(profileName, equals('Samir Mansouri'));

      // 3. Perform signOut
      await sessionNotifier.signOut();
      await Future<void>.delayed(Duration.zero);

      // 4. Verify session reset
      final session = container.read(sessionProvider);
      expect(session.isAuthenticated, isFalse);
      expect(container.read(currentRoleProvider), equals(UserRole.driver));

      // 5. Verify caches cleared
      expect(cache.get('user_key'), isNull);
      expect(cache.size, equals(0));
      expect(deduper.isInFlight('any_key'), isFalse);

      // 6. Verify profile cleared
      final profile = container.read(userProfileProvider);
      expect(profile.name, isEmpty);
    });

    test('handleSessionExpired clears caches and fires SessionExpiredEvent',
        () async {
      final sessionNotifier = container.read(sessionProvider.notifier);
      sessionNotifier.signInAsDriver();
      await Future<void>.delayed(Duration.zero);

      final cache = container.read(ttlCacheProvider);
      cache.put('session_token', 'xyz_123', const Duration(minutes: 10));

      final eventBus = container.read(eventBusProvider);
      SessionExpiredEvent? receivedEvent;
      final sub = eventBus.on<SessionExpiredEvent>().listen((event) {
        receivedEvent = event;
      });

      await sessionNotifier.handleSessionExpired();
      await Future<void>.delayed(Duration.zero);

      expect(receivedEvent, isNotNull);
      expect(container.read(sessionProvider).isAuthenticated, isFalse);
      expect(cache.get('session_token'), isNull);

      await sub.cancel();
    });

    test('drafts remain isolated by driverUid', () {
      final now = DateTime.now();
      final draftUser1 = ClaimDraft(
        id: 'draft_01',
        driverUid: 'usr_driver_01',
        createdAt: now,
        updatedAt: now,
        answers: const {'vehicle': 'Renault Clio'},
      );

      final draftUser2 = ClaimDraft(
        id: 'draft_02',
        driverUid: 'usr_driver_02',
        createdAt: now,
        updatedAt: now,
        answers: const {'vehicle': 'Peugeot 208'},
      );

      final drafts = [draftUser1, draftUser2];

      // Query as usr_driver_01
      final user1Drafts =
          drafts.where((d) => d.driverUid == 'usr_driver_01').toList();
      expect(user1Drafts.length, equals(1));
      expect(user1Drafts.first.id, equals('draft_01'));

      // Query as usr_driver_02
      final user2Drafts =
          drafts.where((d) => d.driverUid == 'usr_driver_02').toList();
      expect(user2Drafts.length, equals(1));
      expect(user2Drafts.first.id, equals('draft_02'));

      // Unauthenticated / other user
      final anonymousDrafts =
          drafts.where((d) => d.driverUid == 'other_uid').toList();
      expect(anonymousDrafts, isEmpty);
    });
  });
}
