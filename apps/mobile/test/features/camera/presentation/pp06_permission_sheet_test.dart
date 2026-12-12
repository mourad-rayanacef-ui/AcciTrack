import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/camera/presentation/widgets/pp06_permission_sheet.dart';

void main() {
  Widget buildTestWidget({
    required VoidCallback onAllow,
    VoidCallback? onNotNow,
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
      home: Scaffold(
        body: Pp06PermissionSheet(
          onAllow: onAllow,
          onNotNow: onNotNow,
        ),
      ),
    );
  }

  group('PP-06 Permission Sheet', () {
    testWidgets('renders title, icon, explanation, and action buttons',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          onAllow: () {},
          onNotNow: () {},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Allow camera access'), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
      expect(
        find.textContaining('AcciTrack needs the camera'),
        findsOneWidget,
      );
      expect(find.text('Allow camera'), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);
    });

    testWidgets('tapping Allow camera calls onAllow callback', (tester) async {
      var allowCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          onAllow: () => allowCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Allow camera'));
      await tester.pumpAndSettle();

      expect(allowCalled, isTrue);
    });

    testWidgets('tapping Not now calls onNotNow callback', (tester) async {
      var notNowCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          onAllow: () {},
          onNotNow: () => notNowCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      expect(notNowCalled, isTrue);
    });
  });
}
