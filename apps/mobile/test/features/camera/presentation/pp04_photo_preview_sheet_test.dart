import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/utils/placeholder_image.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/features/camera/presentation/widgets/pp04_photo_preview_sheet.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

void main() {
  late EvidenceItem testItem;
  late Uint8List dummyBytes;

  setUp(() {
    dummyBytes = PlaceholderImageGenerator.createSolidPng();
    testItem = EvidenceItem(
      id: 'evi_test_01',
      ownerUid: 'usr_01',
      vehicleId: 'veh_01',
      type: EvidenceType.plate,
      webpPath: 'storage/evi_test_01.webp',
      thumbPath: 'storage/evi_test_01_thumb.webp',
      sha256Original: 'original_hash',
      sha256Webp: 'webp_hash',
      width: 1600,
      height: 1200,
      sizeBytes: dummyBytes.length,
      capturedAt: DateTime.now(),
      lat: 36.7538,
      lng: 3.0588,
      accuracyM: 6,
      createdAt: DateTime.now(),
      imageBytes: dummyBytes,
    );
  });

  Widget buildTestWidget({
    required EvidenceItem item,
    required VoidCallback onRetake,
    required VoidCallback onUsePhoto,
  }) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Pp04PhotoPreviewSheet(
        item: item,
        onRetake: onRetake,
        onUsePhoto: onUsePhoto,
      ),
    );
  }

  group('PP-04 Photo Preview Sheet', () {
    testWidgets('renders photo preview, plate badge, and actions',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          item: testItem,
          onRetake: () {},
          onUsePhoto: () {},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Is the plate readable?'), findsOneWidget);
      expect(find.byType(PlateBadge), findsOneWidget);
      expect(find.text('Retake'), findsOneWidget);
      expect(find.text('Use photo'), findsOneWidget);
      expect(find.textContaining('±6 m'), findsOneWidget);
    });

    testWidgets('tapping Retake triggers onRetake callback', (tester) async {
      var retakeCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          item: testItem,
          onRetake: () => retakeCalled = true,
          onUsePhoto: () {},
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Retake'));
      await tester.pumpAndSettle();

      expect(retakeCalled, isTrue);
    });

    testWidgets('tapping Use photo triggers onUsePhoto callback',
        (tester) async {
      var useCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          item: testItem,
          onRetake: () {},
          onUsePhoto: () => useCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Use photo'));
      await tester.pumpAndSettle();

      expect(useCalled, isTrue);
    });
  });
}
