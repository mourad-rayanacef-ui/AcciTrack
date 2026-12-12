import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/utils/placeholder_image.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/storage/application/storage_providers.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/presentation/screens/dr12_storage_item_screen.dart';
import 'package:path/path.dart' as p;

Widget _buildViewerApp({
  required String itemId,
  ProviderContainer? container,
}) {
  final router = GoRouter(
    initialLocation: '/storage/$itemId',
    routes: [
      GoRoute(
        path: '/storage/:id',
        builder: (context, state) => Dr12StorageItemScreen(
          itemId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/storage',
        builder: (context, state) =>
            const Scaffold(body: Text('Storage Screen')),
      ),
      GoRoute(
        path: '/claims',
        builder: (context, state) =>
            const Scaffold(body: Text('Claims Screen')),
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
  group('DR-12 Storage Item Viewer Screen', () {
    testWidgets('renders skeleton while loading', (tester) async {
      final completer = Completer<EvidenceItemWithUsage?>();
      final container = ProviderContainer(
        overrides: [
          storageItemDetailProvider('evi_01').overrideWith(
            (ref) => completer.future,
          ),
        ],
      );

      await tester.pumpWidget(
        _buildViewerApp(itemId: 'evi_01', container: container),
      );
      await tester.pump();

      expect(find.byType(SkeletonBox), findsWidgets);

      completer.complete(null);
      await tester.pumpAndSettle();
    });

    testWidgets('renders empty state when photo is missing', (tester) async {
      final container = ProviderContainer(
        overrides: [
          storageItemDetailProvider('missing').overrideWith(
            (ref) async => null,
          ),
        ],
      );

      await tester.pumpWidget(
        _buildViewerApp(itemId: 'missing', container: container),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No matching photos found in My Storage.'),
        findsOneWidget,
      );
    });

    testWidgets('renders offline banner and loads image from webp file',
        (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('dr12_file_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final webpFile = File(p.join(tempDir.path, 'full.png'))
        ..writeAsBytesSync(PlaceholderImageGenerator.createSolidPng());

      final now = DateTime(2026, 6, 15, 14, 32);
      final record = EvidenceItemWithUsage(
        item: EvidenceItem(
          id: 'evi_file',
          ownerUid: 'usr_driver_01',
          type: EvidenceType.scene,
          webpPath: webpFile.path,
          thumbPath: p.join(tempDir.path, 'thumb.png'),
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
      );

      final container = ProviderContainer(
        overrides: [
          isOnlineProvider.overrideWithValue(false),
          storageItemDetailProvider('evi_file').overrideWith(
            (ref) async => record,
          ),
        ],
      );

      await tester.pumpWidget(
        _buildViewerApp(itemId: 'evi_file', container: container),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(OfflineBanner), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('GPS unavailable'), findsOneWidget);
    });

    testWidgets('renders photo details, metadata rows, and tamper-proof note',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildViewerApp(itemId: 'evi_01'));
      await tester.pumpAndSettle();

      expect(find.text('Scene photo'), findsOneWidget);
      expect(find.text('Renault Clio'), findsOneWidget);
      expect(find.text('Type'), findsOneWidget);
      expect(find.text('Plate'), findsOneWidget);
      expect(find.text('Place'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(
        find.textContaining('Original photo. Time and place were recorded'),
        findsOneWidget,
      );
      expect(find.text('Attach to a claim'), findsOneWidget);
      expect(find.text('Delete photo'), findsOneWidget);
    });

    testWidgets('tapping Delete photo opens confirmation dialog',
        (tester) async {
      await tester.pumpWidget(_buildViewerApp(itemId: 'evi_01'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete photo'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this photo?'), findsOneWidget);
      expect(find.text('Keep it'), findsOneWidget);
    });

    testWidgets('tapping Attach to a claim navigates to /claims',
        (tester) async {
      await tester.pumpWidget(_buildViewerApp(itemId: 'evi_01'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Attach to a claim'));
      await tester.pumpAndSettle();

      expect(find.text('Claims Screen'), findsOneWidget);
    });
  });
}
