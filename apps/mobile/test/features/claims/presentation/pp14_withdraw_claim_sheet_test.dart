import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/presentation/widgets/pp14_withdraw_claim_sheet.dart';

void main() {
  Widget buildTestableWidget({
    Future<Result<void>> Function(String reason)? onConfirm,
    void Function(String?)? onResult,
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              final res = await Pp14WithdrawClaimSheet.show(
                context,
                onConfirm: onConfirm,
              );
              onResult?.call(res);
            },
            child: const Text('Open Sheet'),
          ),
        ),
      ),
    );
  }

  group('PP-14 Withdraw Claim Sheet (S7.6)', () {
    testWidgets('renders radio reasons and buttons, and Keep claim closes',
        (tester) async {
      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Withdraw claim'), findsNWidgets(2));
      expect(find.text('I made a mistake'), findsOneWidget);
      expect(
        find.text('Settled directly with the other driver'),
        findsOneWidget,
      );
      expect(find.text('I no longer want to claim'), findsOneWidget);
      expect(find.text('Other'), findsOneWidget);
      expect(find.text('Keep claim'), findsOneWidget);

      await tester.tap(find.text('Keep claim'));
      await tester.pumpAndSettle();

      expect(find.text('Keep claim'), findsNothing);
    });

    testWidgets(
        'selecting Other reveals note field and submits non-optimistically',
        (tester) async {
      String? capturedReason;
      String? poppedResult;
      await tester.pumpWidget(
        buildTestableWidget(
          onConfirm: (reason) async {
            capturedReason = reason;
            return const Ok(null);
          },
          onResult: (res) => poppedResult = res,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Other'));
      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();

      final noteField = find.byType(TextField);
      await tester.ensureVisible(noteField);
      await tester.enterText(noteField, 'Wrong plate entered');
      await tester.ensureVisible(find.text('Withdraw claim').last);
      await tester.tap(find.text('Withdraw claim').last);
      await tester.pumpAndSettle();

      expect(capturedReason, 'Wrong plate entered');
      expect(poppedResult, 'Wrong plate entered');
      expect(find.text('Keep claim'), findsNothing);
    });

    testWidgets('keeps sheet open and shows error banner on Err result',
        (tester) async {
      String? poppedResult = 'initial';
      await tester.pumpWidget(
        buildTestableWidget(
          onConfirm: (_) async => const Err(NetworkFailure()),
          onResult: (res) => poppedResult = res,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('I made a mistake'));
      await tester.tap(find.text('Withdraw claim').last);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('pp14_error_banner')),
        findsOneWidget,
      );
      expect(find.text('Keep claim'), findsOneWidget);
      expect(poppedResult, 'initial');
    });
  });
}
