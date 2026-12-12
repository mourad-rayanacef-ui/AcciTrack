import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/application/staff_providers.dart';
import 'package:mobile/features/staff/data/repositories/fake_staff_claims_repository.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';
import 'package:mobile/features/staff/domain/repositories/staff_claims_repository.dart';
import 'package:mobile/features/staff/presentation/widgets/pp19_take_case_dialog.dart';
import 'package:mobile/features/staff/presentation/widgets/pp20_request_info_sheet.dart';
import 'package:mobile/features/staff/presentation/widgets/pp21_reject_sheet.dart';
import 'package:mobile/features/staff/presentation/widgets/pp22_approve_sheet.dart';

void main() {
  Future<void> pumpHost(
    WidgetTester tester, {
    required FakeStaffClaimsRepository repo,
    required Widget child,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [staffClaimsRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('PP-19..PP-22 Staff Decision Dialogs & Sheets (S8.1)', () {
    testWidgets('PP-19 assigns awaiting claim via FakeStaffClaimsRepository',
        (tester) async {
      final repo = FakeStaffClaimsRepository();
      final detail = await repo.loadCaseReviewParallel('stf_clm_awaiting');
      final claim = (detail as Ok<ClaimDetailBundle>).value.claim;

      await pumpHost(
        tester,
        repo: repo,
        child: Pp19TakeCaseDialog(claim: claim),
      );

      expect(find.text('Take this case?'), findsOneWidget);
      await tester.tap(find.text('Take this case'));
      await tester.pumpAndSettle();

      final after = await repo.loadCaseReviewParallel('stf_clm_awaiting');
      expect(
        (after as Ok<ClaimDetailBundle>).value.claim.status,
        ClaimStatus.underReview,
      );
    });

    testWidgets('PP-20 submits info request items and moves to requires_info',
        (tester) async {
      final repo = FakeStaffClaimsRepository();
      final detail = await repo.loadCaseReviewParallel('stf_clm_answered');
      final claim = (detail as Ok<ClaimDetailBundle>).value.claim;

      await pumpHost(
        tester,
        repo: repo,
        child: Pp20RequestInfoSheet(claim: claim),
      );

      await tester.enterText(
        find.byType(TextField).first,
        'Need clear plate close-up',
      );
      await tester.tap(find.text('Send request'));
      await tester.pumpAndSettle();

      final after = await repo.loadCaseReviewParallel('stf_clm_answered');
      expect(
        (after as Ok<ClaimDetailBundle>).value.claim.status,
        ClaimStatus.requiresInfo,
      );
    });

    testWidgets('PP-21 validates >=10 char note and rejects claim',
        (tester) async {
      final repo = FakeStaffClaimsRepository();
      final detail = await repo.loadCaseReviewParallel('stf_clm_answered');
      final claim = (detail as Ok<ClaimDetailBundle>).value.claim;

      await pumpHost(
        tester,
        repo: repo,
        child: Pp21RejectSheet(claim: claim),
      );

      await tester.enterText(find.byType(TextField), 'short');
      await tester.tap(find.text('Reject claim').last);
      await tester.pumpAndSettle();
      expect(find.text('Please enter at least 10 characters.'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        'The plate on photo 2 does not match the registered vehicle.',
      );
      await tester.tap(find.text('Reject claim').last);
      await tester.pumpAndSettle();

      final after = await repo.loadCaseReviewParallel('stf_clm_answered');
      expect(
        (after as Ok<ClaimDetailBundle>).value.claim.status,
        ClaimStatus.rejected,
      );
    });

    testWidgets('PP-22 approves claim and schedules office visit',
        (tester) async {
      final repo = FakeStaffClaimsRepository();
      final detail = await repo.loadCaseReviewParallel('stf_clm_answered');
      final claim = (detail as Ok<ClaimDetailBundle>).value.claim;

      await pumpHost(
        tester,
        repo: repo,
        child: Pp22ApproveSheet(claim: claim),
      );

      expect(
        find.text('Recorded only. No money moves in the app.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Approve and notify'));
      await tester.pumpAndSettle();

      final after = await repo.loadCaseReviewParallel('stf_clm_answered');
      expect(
        (after as Ok<ClaimDetailBundle>).value.claim.status,
        ClaimStatus.approved,
      );
    });

    testWidgets('PP-19 shows pending spinner and server error (non-optimistic)',
        (tester) async {
      final completer = Completer<Result<ClaimSummary>>();
      final base = FakeStaffClaimsRepository();
      final detail = await base.loadCaseReviewParallel('stf_clm_awaiting');
      final claim = (detail as Ok<ClaimDetailBundle>).value.claim;

      final repo = _PendingAssignRepo(base, completer);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [staffClaimsRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(body: Pp19TakeCaseDialog(claim: claim)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Take this case'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(const Err(ConflictFailure()));
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('conflict'), findsOneWidget);
    });
  });
}

final class _PendingAssignRepo implements StaffClaimsRepository {
  _PendingAssignRepo(this._inner, this._completer);
  final FakeStaffClaimsRepository _inner;
  final Completer<Result<ClaimSummary>> _completer;

  @override
  Future<Result<ClaimSummary>> assignClaim({
    required String claimId,
    required String adjusterUid,
    required String adjusterName,
  }) =>
      _completer.future;

  @override
  Future<Result<ClaimSummary>> approveClaim({
    required String claimId,
    required ApproveVisitInput officeVisit,
  }) =>
      _inner.approveClaim(claimId: claimId, officeVisit: officeVisit);

  @override
  Future<Result<ClaimSummary>> closeClaim({required String claimId}) =>
      _inner.closeClaim(claimId: claimId);

  @override
  Future<Result<StaffQueueCounts>> fetchQueueCounts({
    required String insurerId,
    required String adjusterUid,
    String? branchId,
  }) =>
      _inner.fetchQueueCounts(
        insurerId: insurerId,
        adjusterUid: adjusterUid,
        branchId: branchId,
      );

  @override
  Future<Result<StaffQueuePage>> fetchQueuePage({
    required String insurerId,
    required StaffQueueTab tab,
    String? adjusterUid,
    String? branchId,
    StaffQueueFilter filter = const StaffQueueFilter(),
    Object? cursor,
    int limit = 25,
  }) =>
      _inner.fetchQueuePage(
        insurerId: insurerId,
        tab: tab,
        adjusterUid: adjusterUid,
        branchId: branchId,
        filter: filter,
        cursor: cursor,
        limit: limit,
      );

  @override
  Future<Result<ClaimDetailBundle>> loadCaseReviewParallel(String claimId) =>
      _inner.loadCaseReviewParallel(claimId);

  @override
  Future<Result<ClaimSummary>> rejectClaim({
    required String claimId,
    required String reasonCode,
    required String note,
  }) =>
      _inner.rejectClaim(claimId: claimId, reasonCode: reasonCode, note: note);

  @override
  Future<Result<ClaimSummary>> requestInfo({
    required String claimId,
    required List<InfoRequestItemInput> items,
    String? message,
  }) =>
      _inner.requestInfo(claimId: claimId, items: items, message: message);

  @override
  Future<Result<PlateCheckResult>> setPlateCheck({
    required String claimId,
    required String result,
  }) =>
      _inner.setPlateCheck(claimId: claimId, result: result);

  @override
  Future<Result<String>> verifyPolicy({
    required String claimId,
    required String vehicleId,
    required String result,
    String? note,
  }) =>
      _inner.verifyPolicy(
        claimId: claimId,
        vehicleId: vehicleId,
        result: result,
        note: note,
      );
}
