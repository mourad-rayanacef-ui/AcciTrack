import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/database/database_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/notifications/deadline_notification_service.dart';
import 'package:mobile/core/notifications/notification_permission_sheet.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/camera/application/camera_providers.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/data/repositories/drift_claim_draft_repository.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/reference/domain/entities/insurer.dart';
import 'package:mobile/features/reference/domain/repositories/reference_repositories.dart';
import 'package:mobile/features/storage/data/repositories/fake_scene_session_repository.dart';
import 'package:mobile/features/storage/data/repositories/fake_storage_repository.dart';
import 'package:mobile/features/vehicles/data/repositories/fake_vehicles_repository.dart';
import 'package:timezone/timezone.dart' as tz;

class _ScheduledCall {
  const _ScheduledCall({
    required this.id,
    required this.scheduledDate,
    required this.title,
    required this.body,
    this.payload,
  });

  final int id;
  final tz.TZDateTime scheduledDate;
  final String title;
  final String body;
  final String? payload;
}

class _SpyNotificationBackend implements LocalNotificationBackend {
  final List<_ScheduledCall> scheduledCalls = [];
  final List<int> cancelledIds = [];
  bool permissionEnabled = false;
  int requestCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> areNotificationsEnabled() async => permissionEnabled;

  @override
  Future<bool> requestNotificationsPermission() async {
    requestCount++;
    permissionEnabled = true;
    return true;
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    required String title,
    required String body,
    String? payload,
  }) async {
    scheduledCalls.add(
      _ScheduledCall(
        id: id,
        scheduledDate: scheduledDate,
        title: title,
        body: body,
        payload: payload,
      ),
    );
  }

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }
}

class _StubInsurersRepo implements InsurersRepository {
  @override
  Future<Result<List<Insurer>>> getInsurers() async => const Ok([
        Insurer(id: 'ins_saa', name: 'SAA Assurances'),
      ]);

  @override
  Future<Result<Insurer?>> getInsurerById(String id) async => const Ok(
        Insurer(id: 'ins_saa', name: 'SAA Assurances'),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DeadlineNotificationService', () {
    test(
      'schedules -48h, -24h, and 0h in Africa/Algiers and skips past slots',
      () async {
        final clock = TestClock(DateTime.utc(2026, 6, 15, 10));
        final backend = _SpyNotificationBackend();
        final service = LocalDeadlineNotificationService(
          clock: clock,
          backend: backend,
        );

        // Deadline 7 days ahead -> all 3 slots are in the future.
        final deadline = DateTime.utc(2026, 6, 22, 10);
        await service.scheduleForTarget(
          targetId: 'draft:d1',
          deadlineAt: deadline,
          localeCode: 'en',
          deepLinkRoute: '/claims/draft/d1',
        );

        expect(backend.cancelledIds, hasLength(3));
        expect(backend.scheduledCalls, hasLength(3));
        expect(
          backend.scheduledCalls[0].scheduledDate.location.name,
          'Africa/Algiers',
        );
        // Africa/Algiers is UTC+1 -> 10:00 UTC is 11:00 Algiers.
        expect(
          backend.scheduledCalls[0].scheduledDate.toUtc(),
          DateTime.utc(2026, 6, 20, 10),
        );
        expect(
          backend.scheduledCalls[1].scheduledDate.toUtc(),
          DateTime.utc(2026, 6, 21, 10),
        );
        expect(
          backend.scheduledCalls[2].scheduledDate.toUtc(),
          DateTime.utc(2026, 6, 22, 10),
        );

        // Advance clock so -48h is now in the past -> only -24h and 0h remain.
        backend.scheduledCalls.clear();
        clock.advance(const Duration(days: 5, hours: 1));
        await service.scheduleForTarget(
          targetId: 'draft:d1',
          deadlineAt: deadline,
          localeCode: 'en',
        );
        expect(backend.scheduledCalls, hasLength(2));
        expect(
          backend.scheduledCalls[0].scheduledDate.toUtc(),
          DateTime.utc(2026, 6, 21, 10),
        );
        expect(
          backend.scheduledCalls[1].scheduledDate.toUtc(),
          DateTime.utc(2026, 6, 22, 10),
        );
      },
    );

    test(
      'ClaimFormController schedules on autosave and cancels on discard',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final clock = TestClock(DateTime.utc(2026, 6, 15, 10));
        final fakeNotif = FakeDeadlineNotificationService(clock: clock);

        final container = ProviderContainer(
          overrides: [
            appEnvProvider.overrideWithValue(const AppEnv('dev')),
            appDatabaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(clock),
            deadlineNotificationServiceProvider.overrideWithValue(fakeNotif),
            claimDraftRepositoryProvider.overrideWithValue(
              DriftClaimDraftRepository(db: db, clock: clock),
            ),
            vehiclesRepositoryProvider.overrideWith(
              (ref) => FakeVehiclesRepository(ref.watch(seedDataProvider)),
            ),
            insurersRepositoryProvider.overrideWithValue(_StubInsurersRepo()),
          ],
        );
        addTearDown(container.dispose);

        final sub = container.listen(
          claimFormControllerProvider(null),
          (_, __) {},
        );
        addTearDown(sub.close);

        final controller =
            container.read(claimFormControllerProvider(null).notifier);
        await controller.initFuture;

        await controller.flushAutosave();
        final draftId = container
            .read(claimFormControllerProvider(null))
            .committedDraft
            .id;

        expect(
          fakeNotif.scheduled.where((r) => r.targetId == 'draft:$draftId'),
          hasLength(3),
        );

        await controller.discardDraft();
        expect(fakeNotif.cancelledTargets, contains('draft:$draftId'));
        expect(
          fakeNotif.scheduled.where((r) => r.targetId == 'draft:$draftId'),
          isEmpty,
        );
      },
    );

    test('CameraController schedules reminder on scene session create',
        () async {
      final clock = TestClock(DateTime.utc(2026, 6, 15, 10));
      final fakeNotif = FakeDeadlineNotificationService(clock: clock);
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final cameraController = CameraController(
        storageRepository: FakeStorageRepository(
          container.read(seedDataProvider),
          clock: clock,
        ),
        sceneSessionRepository: FakeSceneSessionRepository(clock: clock),
        notificationService: fakeNotif,
        clock: clock,
      );
      addTearDown(cameraController.dispose);

      cameraController.configureSceneSession(enabled: true);
      final session = await cameraController.ensureSceneSession();
      await Future<void>.delayed(Duration.zero);

      expect(session, isNotNull);
      expect(
        fakeNotif.scheduled.where(
          (r) => r.targetId == 'scene:${session!.id}',
        ),
        hasLength(3),
      );
    });

    testWidgets(
      'NotificationPermissionSheet explains and requests OS permission once',
      (tester) async {
        resetNotificationPermissionPromptForTest();
        final clock = TestClock(DateTime.utc(2026, 6, 15, 10));
        final fakeNotif = FakeDeadlineNotificationService(
          clock: clock,
          initialPermission: false,
        );
        bool? granted;

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    granted = await maybeRequestDeadlineNotificationPermission(
                      context,
                      fakeNotif,
                    );
                  },
                  child: const Text('Ask'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Ask'));
        await tester.pumpAndSettle();

        expect(find.text('Allow deadline reminders'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('notif_perm_allow_btn')));
        await tester.pumpAndSettle();

        expect(granted, isTrue);
        expect(fakeNotif.requestPermissionCalls, 1);
      },
    );
  });
}
