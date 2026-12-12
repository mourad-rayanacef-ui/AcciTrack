import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/home/presentation/screens/dr01_home_screen.dart';

Widget _buildGoldenApp({required Locale locale}) {
  return ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const Dr01HomeScreen(),
    ),
  );
}

void main() {
  group('DR-01 Home Screen Goldens', () {
    testWidgets('DR-01 matches golden in LTR (English)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _buildGoldenApp(locale: const Locale('en')),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Dr01HomeScreen),
        matchesGoldenFile('goldens/dr01_home_ltr.png'),
      );
    });

    testWidgets('DR-01 matches golden in RTL (Arabic)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _buildGoldenApp(locale: const Locale('ar')),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Dr01HomeScreen),
        matchesGoldenFile('goldens/dr01_home_rtl.png'),
      );
    });
  });
}
