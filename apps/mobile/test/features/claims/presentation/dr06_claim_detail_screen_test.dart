import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/claims/presentation/screens/dr06_claim_detail_screen.dart';

void main() {
  Widget buildTestableWidget({required String claimId}) {
    return ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Dr06ClaimDetailScreen(claimId: claimId),
      ),
    );
  }

  group('DR-06 Claim Detail Screen', () {
    testWidgets('renders claim detail, vehicle info and action banners',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget(claimId: 'clm_01'));
      await tester.pumpAndSettle();

      expect(find.text('AT-2026-0148'), findsOneWidget);
      expect(find.text('Vehicle & Insurance'), findsOneWidget);
      expect(find.text('Attached evidence'), findsOneWidget);
      expect(
        find.text('Action required: Additional information requested'),
        findsOneWidget,
      );
      expect(find.text('Reply now'), findsOneWidget);
      expect(find.text('Open chat'), findsOneWidget);
    });

    testWidgets('renders office visit banner when scheduled', (tester) async {
      await tester.pumpWidget(buildTestableWidget(claimId: 'clm_02'));
      await tester.pumpAndSettle();

      expect(find.text('ACC-2026-000102'), findsOneWidget);
      expect(find.text('Office visit scheduled'), findsOneWidget);
      expect(find.text('View appointment'), findsOneWidget);
    });
  });
}
