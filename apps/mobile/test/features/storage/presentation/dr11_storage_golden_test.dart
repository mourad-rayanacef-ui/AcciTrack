import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/features/storage/presentation/screens/dr11_storage_screen.dart';

Widget _buildStorageGoldenApp({required Locale locale}) {
  return ProviderScope(
    overrides: [
      clockProvider.overrideWithValue(
        TestClock(DateTime(2026, 6, 15, 14, 32)),
      ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const Dr11StorageScreen(),
    ),
  );
}

void main() {
  group('DR-11 Storage Screen Goldens', () {
    testWidgets('DR-11 matches golden in LTR (English)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _buildStorageGoldenApp(locale: const Locale('en')),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Dr11StorageScreen),
        matchesGoldenFile('goldens/dr11_storage_ltr.png'),
      );
    });

    testWidgets('DR-11 matches golden in RTL (Arabic)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _buildStorageGoldenApp(locale: const Locale('ar')),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Dr11StorageScreen),
        matchesGoldenFile('goldens/dr11_storage_rtl.png'),
      );
    });
  });
}
