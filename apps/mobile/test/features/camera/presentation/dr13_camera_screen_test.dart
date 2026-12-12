import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/features/camera/application/camera_providers.dart';
import 'package:mobile/features/camera/presentation/screens/dr13_camera_screen.dart';
import 'package:mobile/features/camera/presentation/widgets/pp04_photo_preview_sheet.dart';
import 'package:mobile/features/camera/presentation/widgets/pp06_permission_sheet.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/storage/data/repositories/fake_storage_repository.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

void main() {
  late FakeStorageRepository fakeStorageRepo;

  setUp(() {
    fakeStorageRepo = FakeStorageRepository(SeedData());
  });

  Widget buildTestScreen({
    bool isOffline = false,
    bool permissionGranted = true,
    EvidenceType initialMode = EvidenceType.plate,
  }) {
    return ProviderScope(
      overrides: [
        storageRepositoryProvider.overrideWithValue(fakeStorageRepo),
        isOfflineProvider.overrideWith((ref) => isOffline),
        cameraControllerProvider.overrideWith(
          (ref) => CameraController(
            storageRepository: fakeStorageRepo,
            initialMode: initialMode,
          )..setPermission(granted: permissionGranted),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Dr13CameraScreen(),
      ),
    );
  }

  group('DR-13 Camera Screen', () {
    testWidgets(
      'renders camera interface, top bar, pills, reticle, and shutter',
      (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      expect(find.text('Plate close-up'), findsOneWidget);
      expect(find.text('1 photo required'), findsOneWidget);
      expect(find.text('Plate'), findsOneWidget);
      expect(find.text('Scene'), findsOneWidget);
      expect(find.text('Document'), findsOneWidget);
      expect(find.text('Other'), findsOneWidget);
      expect(
        find.text('Fit the whole plate inside the frame'),
        findsOneWidget,
      );
      expect(find.text('Expected'), findsOneWidget);
      expect(find.byType(PlateBadge), findsOneWidget);
      expect(find.textContaining('12345 116 16'), findsOneWidget);
      expect(find.text('GPS ±6 m · 14:32'), findsOneWidget);
      expect(find.byKey(const Key('camera_shutter_button')), findsOneWidget);
      expect(
        find.textContaining('Photos can only be taken here'),
        findsOneWidget,
      );
    });

    testWidgets('switching mode updates title and guidance text',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Scene'));
      await tester.pumpAndSettle();

      expect(find.text('Scene overview'), findsOneWidget);
      expect(
        find.text('Capture the accident scene and road context'),
        findsOneWidget,
      );
    });

    testWidgets('tapping shutter button captures photo and opens PP-04 preview',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('camera_shutter_button')));
      await tester.pumpAndSettle();

      // PP-04 dialog should be open
      expect(find.byType(Pp04PhotoPreviewSheet), findsOneWidget);
      expect(find.text('Use photo'), findsOneWidget);

      // Confirm photo
      await tester.tap(find.text('Use photo'));
      await tester.pumpAndSettle();

      // Back on camera screen, "Use 1" button should now be visible
      expect(find.byKey(const Key('camera_use_button')), findsOneWidget);
      expect(find.text('Use 1'), findsOneWidget);
    });

    testWidgets('permission denied displays overlay and opens PP-06',
        (tester) async {
      await tester.pumpWidget(buildTestScreen(permissionGranted: false));
      await tester.pumpAndSettle();

      expect(find.text('Grant Camera Permissions'), findsOneWidget);
      expect(find.text('Open Settings'), findsOneWidget);

      await tester.tap(find.text('Grant Camera Permissions'));
      await tester.pumpAndSettle();

      expect(find.byType(Pp06PermissionSheet), findsOneWidget);
      expect(find.text('Allow camera'), findsOneWidget);
    });

    testWidgets('offline state displays offline banner', (tester) async {
      await tester.pumpWidget(buildTestScreen(isOffline: true));
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(
        find.textContaining('Offline mode: photos are saved locally'),
        findsOneWidget,
      );
    });
  });
}
