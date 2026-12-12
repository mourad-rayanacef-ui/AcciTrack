import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/features/staff/presentation/screens/ad01_queue_screen.dart';
import 'package:mobile/shared/domain/user_role.dart';

void main() {
  Widget buildTestable({UserRole role = UserRole.adjuster}) {
    return ProviderScope(
      overrides: [
        currentRoleProvider.overrideWith((ref) => RoleController(role)),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: Ad01QueueScreen(),
      ),
    );
  }

  group('AD-01 Claims Queue Screen (S8.1)', () {
    testWidgets(
      'renders prototype tabs, awaiting_review claims, and Take CTA',
      (tester) async {
      await tester.pumpWidget(buildTestable());
      await tester.pumpAndSettle();

      expect(find.text('Claims queue'), findsOneWidget);
      expect(find.textContaining('New ·'), findsOneWidget);
      expect(find.textContaining('Mine ·'), findsOneWidget);
      expect(find.textContaining('All ·'), findsOneWidget);

      // Prototype awaiting_review claims are visible on New tab.
      expect(find.textContaining('AT-2026-0152'), findsOneWidget);
      expect(find.textContaining('AT-2026-0150'), findsOneWidget);
      expect(find.text('Added later'), findsOneWidget);
      expect(find.text('Take this case'), findsWidgets);

      // Switch to Mine tab: answered info request + injury + requires_info.
      await tester.tap(find.textContaining('Mine ·'));
      await tester.pumpAndSettle();

      expect(find.textContaining('AT-2026-0148'), findsOneWidget);
      expect(find.text('Answer received'), findsOneWidget);
      expect(find.textContaining('AT-2026-0145'), findsOneWidget);
      expect(find.text('Injury'), findsOneWidget);
      expect(find.textContaining('AT-2026-0139'), findsOneWidget);
    });

    testWidgets('search filters queue by claim number', (tester) async {
      await tester.pumpWidget(buildTestable());
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('All ·'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'AT-2026-0145');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('ad01_claim_stf_clm_injury')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('ad01_claim_stf_clm_awaiting')),
        findsNothing,
      );
    });
  });
}
