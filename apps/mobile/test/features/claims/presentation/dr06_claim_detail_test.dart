import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/domain/repositories/claims_repository.dart';
import 'package:mobile/features/claims/presentation/screens/dr06_claim_detail_screen.dart';
import 'package:mobile/features/claims/presentation/widgets/schema_answer_view.dart';

class _ErrorDetailRepo implements ClaimsRepository {
  @override
  Future<Result<ClaimDetailBundle>> loadClaimDetailParallel(
    String claimId,
  ) async =>
      const Err(NetworkFailure());

  @override
  Stream<List<ClaimSummary>> watchDriverClaims({
    required String driverUid,
    int limit = 25,
  }) =>
      Stream.value(const []);

  @override
  Future<Result<ClaimsPage>> fetchDriverClaimsPage({
    required String driverUid,
    Object? cursor,
    int limit = 25,
  }) async =>
      const Ok(ClaimsPage(items: [], hasMore: false));

  @override
  Future<Result<List<ClaimSummary>>> getActiveClaims({
    String? driverUid,
  }) async =>
      const Ok([]);

  @override
  Future<Result<ClaimSummary>> getClaimById(String id) async =>
      const Err(NotFoundFailure());

  @override
  Future<Result<List<ClaimSummary>>> getClaims({
    String? driverUid,
    ClaimStatus? status,
  }) async =>
      const Ok([]);

  @override
  Future<Result<ClaimSummary>> saveClaim(ClaimSummary claim) async => Ok(claim);

  @override
  Future<Result<void>> withdrawClaim({
    required String claimId,
    String? reason,
  }) async =>
      const Ok(null);
}

void main() {
  group('DR-06 Claim Detail Parallel, Timeline, Answers & States (S7.1)', () {
    testWidgets(
      'renders deadline chip, events timeline, disabled coming-soon chat, '
      'and SchemaAnswerView',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('en'),
              home: Dr06ClaimDetailScreen(claimId: 'clm_01'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('dr06_deadline_chip')),
          findsOneWidget,
        );
        expect(find.text('Claim sent'), findsOneWidget);
        expect(find.text('Received by insurer'), findsOneWidget);
        expect(find.text('Coming soon'), findsOneWidget);

        // Chat button is disabled until S8.
        final chatButtonFinder = find.widgetWithText(
          OutlinedButton,
          'Open chat',
        );
        expect(chatButtonFinder, findsOneWidget);
        expect(
          tester.widget<OutlinedButton>(chatButtonFinder).onPressed,
          isNull,
        );

        // Scroll to Claim answers card and open SchemaAnswerView sheet.
        final answersCard = find.byKey(const ValueKey('dr06_answers_card'));
        await tester.ensureVisible(answersCard);
        await tester.tap(answersCard);
        await tester.pumpAndSettle();

        expect(find.byType(SchemaAnswerView), findsOneWidget);
        expect(find.text('Peugeot 208'), findsOneWidget);
      },
    );

    testWidgets('renders error state with Retry on load failure',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            claimsRepositoryProvider.overrideWithValue(_ErrorDetailRepo()),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('en'),
            home: Dr06ClaimDetailScreen(claimId: 'clm_missing'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Failed to load claim details'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}
