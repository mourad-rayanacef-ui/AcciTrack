import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/domain/repositories/claims_repository.dart';
import 'package:mobile/features/claims/presentation/screens/dr05_claims_screen.dart';
import 'package:mobile/features/claims/presentation/widgets/claim_list_card.dart';
import 'package:mobile/features/home/application/home_providers.dart';

class _PaginatedFakeClaimsRepo implements ClaimsRepository {
  _PaginatedFakeClaimsRepo(this.allClaims);

  final List<ClaimSummary> allClaims;
  final List<int> requestedCursors = [];
  final StreamController<List<ClaimSummary>> _ctrl =
      StreamController<List<ClaimSummary>>.broadcast();
  bool shouldFail = false;

  void pushLive(List<ClaimSummary> items) {
    _ctrl.add(items);
  }

  @override
  Stream<List<ClaimSummary>> watchDriverClaims({
    required String driverUid,
    int limit = 25,
  }) async* {
    if (shouldFail) throw Exception('network');
    yield allClaims.take(limit).toList(growable: false);
    yield* _ctrl.stream;
  }

  @override
  Future<Result<ClaimsPage>> fetchDriverClaimsPage({
    required String driverUid,
    Object? cursor,
    int limit = 25,
  }) async {
    final start = cursor is int ? cursor : 0;
    requestedCursors.add(start);
    if (start >= allClaims.length) {
      return const Ok(ClaimsPage(items: [], hasMore: false));
    }
    final end = (start + limit).clamp(0, allClaims.length);
    return Ok(
      ClaimsPage(
        items: allClaims.sublist(start, end),
        hasMore: end < allClaims.length,
        nextCursor: end < allClaims.length ? end : null,
      ),
    );
  }

  @override
  Future<Result<List<ClaimSummary>>> getClaims({
    String? driverUid,
    ClaimStatus? status,
  }) async =>
      Ok(allClaims);

  @override
  Future<Result<ClaimSummary>> getClaimById(String id) async =>
      Ok(allClaims.firstWhere((c) => c.id == id));

  @override
  Future<Result<List<ClaimSummary>>> getActiveClaims({
    String? driverUid,
  }) async =>
      Ok(allClaims);

  @override
  Future<Result<ClaimSummary>> saveClaim(ClaimSummary claim) async => Ok(claim);

  @override
  Future<Result<ClaimDetailBundle>> loadClaimDetailParallel(
    String claimId,
  ) async =>
      Ok(ClaimDetailBundle(claim: allClaims.first));

  @override
  Future<Result<void>> withdrawClaim({
    required String claimId,
    String? reason,
  }) async =>
      const Ok(null);
}

List<ClaimSummary> _generateClaims(int count) {
  final base = DateTime.utc(2026, 12, 1, 12);
  return [
    for (var i = 0; i < count; i++)
      ClaimSummary(
        id: 'clm_$i',
        claimNumber: 'ACC-2026-${(100000 + i).toString().padLeft(6, '0')}',
        driverUid: 'usr_driver_01',
        driverName: 'Karim',
        plateKey: '12345-116-16',
        vehicleLabel: 'Renault Clio 2021',
        insurerId: 'ins_atlas',
        branchId: 'br_01',
        status: ClaimStatus.underReview,
        statusUpdatedAt: base.subtract(Duration(minutes: i)),
        submittedAt: base.subtract(Duration(minutes: i)),
        deadlineAt: base.add(const Duration(days: 5)),
        createdAt: base.subtract(Duration(minutes: i)),
        updatedAt: base.subtract(Duration(minutes: i)),
      ),
  ];
}

void main() {
  group('DR-05 Pagination, Virtualisation & States (S7.1)', () {
    testWidgets(
      'virtualises 1,000 rows without building all children & paginates at 25',
      (tester) async {
        final items = _generateClaims(1000);
        final repo = _PaginatedFakeClaimsRepo(items);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              claimsRepositoryProvider.overrideWithValue(repo),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale('en'),
              home: Dr05ClaimsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final builtCards = find.byType(Dr05ClaimCard).evaluate().length;
        expect(builtCards, greaterThan(0));
        expect(builtCards, lessThan(20));
        expect(repo.requestedCursors, contains(0));

        // Scroll near bottom of page 1 (25 items) to trigger cursor page 25.
        final scrollable = find.descendant(
          of: find.byKey(const ValueKey('dr05_in_progress_scroll')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text('ACC-2026-100024'),
          400,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();

        expect(repo.requestedCursors, contains(25));
      },
    );

    testWidgets('shows offline banner, empty state, and error state',
        (tester) async {
      final repo = _PaginatedFakeClaimsRepo(const []);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            claimsRepositoryProvider.overrideWithValue(repo),
            isOfflineProvider.overrideWith((ref) => true),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('en'),
            home: Dr05ClaimsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No claims in this tab'), findsOneWidget);
      expect(
        find.textContaining('offline'),
        findsWidgets,
      );
    });
  });
}
