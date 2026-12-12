import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/presentation/screens/pp01_claim_form_sheet.dart';

Widget _buildGoldenApp({required Locale locale}) {
  return ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const Scaffold(body: Pp01ClaimFormSheet()),
    ),
  );
}

void main() {
  group('PP-01 Claim Form Step Goldens', () {
    testWidgets('PP-01 Step 2 matches golden', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildGoldenApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      // Advance to step 2
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Pp01ClaimFormSheet),
        matchesGoldenFile('goldens/pp01_step02_accident.png'),
      );
    });

    testWidgets('PP-01 Step 5 matches golden', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildGoldenApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      final controller =
          tester.state<ConsumerState>(find.byType(Pp01ClaimFormSheet));
      final ref = controller.ref;
      ref.read(claimFormControllerProvider(null).notifier).goToStep(4);
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Pp01ClaimFormSheet),
        matchesGoldenFile('goldens/pp01_step05_circumstances.png'),
      );
    });

    testWidgets('PP-01 Step 9 matches golden', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildGoldenApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      final controller =
          tester.state<ConsumerState>(find.byType(Pp01ClaimFormSheet));
      final ref = controller.ref;
      ref.read(claimFormControllerProvider(null).notifier).goToStep(8);
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Pp01ClaimFormSheet),
        matchesGoldenFile('goldens/pp01_step09_photos.png'),
      );
    });

    testWidgets('PP-01 Step 11 matches golden', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildGoldenApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      final controller =
          tester.state<ConsumerState>(find.byType(Pp01ClaimFormSheet));
      final ref = controller.ref;
      ref.read(claimFormControllerProvider(null).notifier).goToStep(10);
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Pp01ClaimFormSheet),
        matchesGoldenFile('goldens/pp01_step11_review.png'),
      );
    });
  });
}
