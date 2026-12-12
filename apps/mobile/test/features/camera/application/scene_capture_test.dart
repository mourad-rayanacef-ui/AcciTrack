import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/database/app_database.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/routing/guards/route_guards.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/camera/application/camera_providers.dart';
import 'package:mobile/features/camera/data/sources/fake_camera_source.dart';
import 'package:mobile/features/camera/domain/services/camera_source.dart';
import 'package:mobile/features/camera/presentation/widgets/scene_capture_done_sheet.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/storage/data/repositories/drift_evidence_repository.dart';
import 'package:mobile/features/storage/data/repositories/drift_scene_session_repository.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/scene_session.dart';
import 'package:mobile/shared/domain/user_role.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Scene capture (F-09)', () {
    late AppDatabase db;
    late TestClock clock;
    late DriftSceneSessionRepository sceneRepo;
    late DriftEvidenceRepository storageRepo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      clock = TestClock(DateTime(2026, 6, 12, 16, 45));
      sceneRepo = DriftSceneSessionRepository(db: db, clock: clock);
      storageRepo = DriftEvidenceRepository(
        db: db,
        ownerUid: 'usr_1',
        clock: clock,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('creates scene_session, attaches up to 20 shots, and caps at 20',
        () async {
      final ctrl = CameraController(
        storageRepository: storageRepo,
        cameraSource: FakeCameraSource(
          simulatedGps: const GpsFix(lat: 36.75, lng: 3.05, accuracyM: 4),
        ),
        sceneSessionRepository: sceneRepo,
        clock: clock,
        initialMode: EvidenceType.scene,
        isSceneSession: true,
        ownerUid: 'usr_1',
      );

      final session = await ctrl.ensureSceneSession();
      expect(session, isNotNull);
      expect(session!.lat, 36.75);
      expect(session.lng, 3.05);

      for (var i = 0; i < 20; i++) {
        clock.advance(const Duration(seconds: 1));
        final shot = await ctrl.capturePhoto();
        expect(shot.sceneId, session.id);
      }

      expect(ctrl.state.sessionItems.length, 20);
      expect(ctrl.state.isSceneLimitReached, isTrue);
      expect(ctrl.capturePhoto, throwsStateError);
    });

    test('never blocks /camera under hard subscription enforcement', () {
      const guard = EntitlementGuard();
      final ctx = RouteGuardContext(
        uri: Uri(path: '/camera', queryParameters: const {'type': 'scene'}),
        session: const AuthSession(isAuthenticated: true),
        role: UserRole.driver,
        remoteConfig: const LocalRemoteConfigService(
          subscriptionEnforcement: 'hard',
        ),
        hasActiveSubscription: false,
      );

      expect(guard.redirect(ctx), isNull);
    });

    test('prefills ClaimFormController from scene_session and marks attached',
        () async {
      final sessionRes = await sceneRepo.createSession(
        ownerUid: 'usr_1',
        lat: 36.7538,
        lng: 3.0588,
        accuracyM: 5,
      );
      final session = (sessionRes as Ok<SceneSession>).value;

      await storageRepo.addEvidenceItem(
        EvidenceItem(
          id: 'scene_shot_1',
          ownerUid: 'usr_1',
          sceneId: session.id,
          type: EvidenceType.scene,
          webpPath: '/tmp/s1.webp',
          thumbPath: '/tmp/s1_t.webp',
          sha256Original: 'o1',
          sha256Webp: 'w1',
          width: 1600,
          height: 1200,
          sizeBytes: 5000,
          capturedAt: clock.now(),
          createdAt: clock.now(),
        ),
      );

      final container = ProviderContainer(
        overrides: [
          sceneSessionRepositoryProvider.overrideWithValue(sceneRepo),
          storageRepositoryProvider.overrideWithValue(storageRepo),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(
        claimFormControllerProvider(null),
        (_, __) {},
      );
      addTearDown(sub.close);

      final ctrl = container.read(claimFormControllerProvider(null).notifier);
      await ctrl.prefillFromSceneSession(session.id);

      final draft =
          container.read(claimFormControllerProvider(null)).workingDraft;
      expect(draft.answers['accident_at'], '2026-06-12T16:45');
      expect(
        (draft.answers['accident_location']! as Map)['lat'],
        36.7538,
      );
      expect(draft.evidenceSlots['scene_photos'], ['scene_shot_1']);

      final sessionResult = await sceneRepo.getSessionById(session.id);
      final updatedSession = (sessionResult as Ok<SceneSession>).value;
      expect(updatedSession.status, SceneSessionStatus.attached);
    });

    testWidgets('SceneCaptureDoneSheet offers Start claim now and Later',
        (tester) async {
      SceneCaptureDoneAction? chosen;
      final session = SceneSession(
        id: 'sc_1',
        ownerUid: 'usr_1',
        createdAt: DateTime(2026, 6, 12, 16, 45),
        lat: 36.7538,
        lng: 3.0588,
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  chosen = await SceneCaptureDoneSheet.show(
                    context,
                    photoCount: 3,
                    session: session,
                  );
                },
                child: const Text('Show Done'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Done'));
      await tester.pumpAndSettle();

      expect(find.text('Scene photos saved'), findsOneWidget);
      expect(
        find.text('3 photos saved to My Storage on this device.'),
        findsOneWidget,
      );
      expect(find.text('Start claim now'), findsOneWidget);
      expect(find.text('Later'), findsOneWidget);

      await tester.tap(find.text('Start claim now'));
      await tester.pumpAndSettle();
      expect(chosen, SceneCaptureDoneAction.startClaimNow);
    });
  });
}
