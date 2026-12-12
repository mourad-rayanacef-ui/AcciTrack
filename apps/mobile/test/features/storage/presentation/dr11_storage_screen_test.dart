import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/placeholder_image.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/storage/application/storage_providers.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/presentation/screens/dr11_storage_screen.dart';
import 'package:path/path.dart' as p;

Widget _buildStorageApp({
  ProviderContainer? container,
}) {
  final router = GoRouter(
    initialLocation: '/storage',
    routes: [
      GoRoute(
        path: '/storage',
        builder: (context, state) => const Dr11StorageScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) => Scaffold(
              body: Text('Viewer for ${state.pathParameters['id']}'),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/camera',
        builder: (context, state) =>
            const Scaffold(body: Text('Camera Screen')),
      ),
    ],
  );

  return UncontrolledProviderScope(
    container: container ?? ProviderContainer(),
    child: MaterialApp.router(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    ),
  );
}

void main() {
  group('DR-11 My Storage Screen', () {
    testWidgets('renders header, notice banner, filters, and photo grid',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildStorageApp());
      await tester.pumpAndSettle();

      expect(find.text('My storage'), findsOneWidget);
      expect(
        find.textContaining('photos · kept on this device'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Only photos taken in AcciTrack are kept here'),
        findsOneWidget,
      );
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Scene'), findsWidgets);
      expect(find.text('Plate'), findsWidgets);
      expect(find.text('Constat'), findsWidgets);
      expect(find.byKey(const Key('storage_vehicle_filter')), findsOneWidget);
      expect(find.text('Take a photo'), findsOneWidget);
    });

    testWidgets('renders skeleton while loading', (tester) async {
      final completer = Completer<List<EvidenceItemWithUsage>>();
      final container = ProviderContainer(
        overrides: [
          storageItemsWithUsageProvider.overrideWith(
            (ref) => Stream.fromFuture(completer.future),
          ),
        ],
      );

      await tester.pumpWidget(_buildStorageApp(container: container));
      await tester.pump();

      expect(find.byType(SkeletonBox), findsWidgets);

      completer.complete(const []);
      await tester.pumpAndSettle();
    });

    testWidgets('renders offline banner when disconnected', (tester) async {
      final container = ProviderContainer(
        overrides: [
          isOnlineProvider.overrideWithValue(false),
        ],
      );

      await tester.pumpWidget(_buildStorageApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(OfflineBanner), findsOneWidget);
    });

    testWidgets('renders file-based thumbnail from thumbPath', (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('dr11_file_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final thumbFile = File(p.join(tempDir.path, 't1_thumb.png'))
        ..writeAsBytesSync(PlaceholderImageGenerator.createSolidPng());

      final now = DateTime(2026, 6, 15, 14, 32);
      final record = EvidenceItemWithUsage(
        item: EvidenceItem(
          id: 'evi_file_1',
          ownerUid: 'usr_driver_01',
          type: EvidenceType.scene,
          webpPath: p.join(tempDir.path, 't1.webp'),
          thumbPath: thumbFile.path,
          sha256Original: 'a',
          sha256Webp: 'b',
          width: 1600,
          height: 1200,
          sizeBytes: 1000,
          capturedAt: now,
          createdAt: now,
        ),
        isUsed: false,
        links: const [],
        daysLeft: 4,
      );

      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(TestClock(now)),
          storageItemsWithUsageProvider.overrideWith(
            (ref) => Stream.value([record]),
          ),
        ],
      );

      await tester.pumpWidget(_buildStorageApp(container: container));
      await tester.pump();
      await tester.pump();

      expect(
        find.byKey(const ValueKey('storage_tile_evi_file_1')),
        findsOneWidget,
      );
      expect(find.text('4 days'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('tapping photo tile navigates to viewer', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildStorageApp());
      await tester.pumpAndSettle();

      final firstTile = find.byKey(const ValueKey('storage_tile_evi_01'));
      await tester.tap(firstTile);
      await tester.pumpAndSettle();

      expect(find.text('Viewer for evi_01'), findsOneWidget);
    });

    testWidgets('tapping Take a photo navigates to /camera', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildStorageApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Take a photo'));
      await tester.pumpAndSettle();

      expect(find.text('Camera Screen'), findsOneWidget);
    });

    testWidgets('renders empty state when no photos available', (tester) async {
      final container = ProviderContainer(
        overrides: [
          storageItemsWithUsageProvider.overrideWith(
            (ref) => Stream.value(const []),
          ),
        ],
      );

      await tester.pumpWidget(_buildStorageApp(container: container));
      await tester.pumpAndSettle();

      expect(find.text('No stored photos'), findsOneWidget);
      expect(
        find.textContaining('Photos taken in-app will appear here'),
        findsOneWidget,
      );
    });

    testWidgets('renders error view with retry on failure', (tester) async {
      var retried = false;
      final container = ProviderContainer(
        overrides: [
          storageItemsWithUsageProvider.overrideWith((ref) {
            if (!retried) {
              return Stream.error(Exception('Failed to load storage'));
            }
            return Stream.value(const []);
          }),
        ],
      );

      await tester.pumpWidget(_buildStorageApp(container: container));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      retried = true;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('No stored photos'), findsOneWidget);
    });
  });
}
