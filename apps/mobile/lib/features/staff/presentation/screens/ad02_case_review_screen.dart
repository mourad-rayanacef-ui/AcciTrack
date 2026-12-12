import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/application/staff_providers.dart';
import 'package:mobile/features/staff/presentation/widgets/pp19_take_case_dialog.dart';
import 'package:mobile/features/staff/presentation/widgets/pp20_request_info_sheet.dart';
import 'package:mobile/features/staff/presentation/widgets/pp21_reject_sheet.dart';
import 'package:mobile/features/staff/presentation/widgets/pp22_approve_sheet.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_case_sections.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_evidence_grid.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_formatters.dart';
import 'package:url_launcher/url_launcher.dart';

class Ad02CaseReviewScreen extends ConsumerWidget {
  const Ad02CaseReviewScreen({
    required this.claimId,
    this.readOnly = false,
    super.key,
  });

  final String claimId;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isOffline = !ref.watch(isOnlineProvider);
    final effectiveReadOnly = readOnly || ref.watch(staffIsReadOnlyProvider);
    final isBusy = ref.watch(staffActionBusyProvider);
    final bundleAsync = ref.watch(staffCaseReviewProvider(claimId));
    final schema = ref.watch(
      claimDetailSchemaProvider.select((s) => s.valueOrNull),
    );
    final now = ref.read(clockProvider).now();

    return bundleAsync.when(
      loading: () => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(l10n?.ad01StatusInReview ?? 'Case review')),
        body: Column(
          children: [
            if (isOffline) const OfflineBanner(),
            const Expanded(child: _Ad02Skeleton()),
          ],
        ),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: Text(l10n?.ad01StatusInReview ?? 'Case review')),
        body: Column(
          children: [
            if (isOffline) const OfflineBanner(),
            Expanded(
              child: ErrorView(
                error: err,
                onRetry: () => ref.invalidate(staffCaseReviewProvider(claimId)),
              ),
            ),
          ],
        ),
      ),
      data: (bundle) {
        final claim = bundle.claim;
        final (statusLabel, statusType) =
            StaffFormatters.statusBadge(claim, l10n);
        final phone = claim.driverPhone ??
            bundle.answers?.answers['insured_phone']?.toString();
        final policyNo =
            bundle.answers?.vehicleSnapshot['policyNumber']?.toString() ??
                'POL-2041';
        final platePhoto = bundle.evidence
            .where((e) => e.type == 'plate')
            .firstOrNull;
        final effectiveVehicleId = (claim.vehicleId != null &&
                claim.vehicleId!.isNotEmpty)
            ? claim.vehicleId!
            : (bundle.answers?.vehicleSnapshot['id']?.toString() ?? '');
        final sentAgo = StaffFormatters.relativeAgo(claim.submittedAt, now);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  claim.claimNumber.toLtrIsolate(),
                  style: AppTypography.h3,
                ),
                Text(
                  '${StaffFormatters.formatShortDateTime(claim.submittedAt)}'
                  ' · $sentAgo',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                child: Center(
                  child: StatusChip(label: statusLabel, type: statusType),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              if (isOffline) const OfflineBanner(),
              if (effectiveReadOnly)
                Container(
                  width: double.infinity,
                  color: AppColors.neutralBg,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    l10n?.ad02ReadOnlyBanner ?? 'Read-only view',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.neutral,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Expanded(
                child: bundle.evidence.isEmpty && bundle.answers == null
                    ? EmptyState(title: l10n?.dr06NotFound ?? 'Claim empty')
                    : RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(staffCaseReviewProvider(claimId));
                          await ref.read(
                            staffCaseReviewProvider(claimId).future,
                          );
                        },
                        child: ListView(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          children: [
                            StaffDriverVehicleCard(
                              claim: claim,
                              phone: phone,
                              onCall: phone == null || phone.trim().isEmpty
                                  ? null
                                  : () => _callPhone(phone),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            StaffPlateCompareCard(
                              claim: claim,
                              platePhoto: platePhoto,
                              readOnly: effectiveReadOnly,
                              isBusy: isBusy,
                              onOpenPlatePhoto: bundle.evidence.isEmpty
                                  ? null
                                  : () => _openPhotoViewer(
                                        context,
                                        claim.id,
                                        (platePhoto ?? bundle.evidence.first)
                                            .id,
                                        effectiveReadOnly,
                                      ),
                              onSetPlateCheck: (result) => _setPlateCheck(
                                context,
                                ref,
                                claim.id,
                                result,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            StaffPolicyCard(
                              policyNumber: policyNo,
                              policyStatus: claim.policyVerificationStatus,
                              readOnly: effectiveReadOnly,
                              isBusy: isBusy,
                              onConfirmPolicy: effectiveVehicleId.isEmpty
                                  ? null
                                  : () => _verifyPolicy(
                                        context,
                                        ref,
                                        claim.id,
                                        effectiveVehicleId,
                                      ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            StaffEvidenceGridCard(
                              claimId: claim.id,
                              evidence: bundle.evidence,
                              onOpenPhoto: (ev) => _openPhotoViewer(
                                context,
                                claim.id,
                                ev.id,
                                effectiveReadOnly,
                              ),
                            ),
                            if (bundle.infoResponses.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.md),
                              StaffInfoResponsesCard(
                                items: bundle.infoResponses,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            StaffDeclaredFactsCard(
                              answers: bundle.answers,
                              schema: schema,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            StaffTimelineCard(events: bundle.events),
                            const SizedBox(height: AppSpacing.xl),
                          ],
                        ),
                      ),
              ),
            ],
          ),
          bottomNavigationBar: effectiveReadOnly
              ? null
              : _StaffActionBar(
                  claim: claim,
                  isBusy: isBusy,
                ),
        );
      },
    );
  }

  void _openPhotoViewer(
    BuildContext context,
    String claimId,
    String evidenceId,
    bool readOnly,
  ) {
    final roParam = readOnly ? '?readOnly=1' : '';
    context.push('/staff/claims/$claimId/photos/$evidenceId$roParam');
  }

  Future<void> _callPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _verifyPolicy(
    BuildContext context,
    WidgetRef ref,
    String claimId,
    String vehicleId,
  ) async {
    ref.read(staffActionBusyProvider.notifier).state = true;
    final res = await ref.read(staffDecisionControllerProvider).verifyPolicy(
          claimId: claimId,
          vehicleId: vehicleId,
          result: 'verified',
        );
    if (context.mounted) {
      ref.read(staffActionBusyProvider.notifier).state = false;
      if (res is Err) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.errorUnknown ?? 'Action failed',
            ),
          ),
        );
      }
    }
  }

  Future<void> _setPlateCheck(
    BuildContext context,
    WidgetRef ref,
    String claimId,
    String result,
  ) async {
    ref.read(staffActionBusyProvider.notifier).state = true;
    final res = await ref
        .read(staffDecisionControllerProvider)
        .setPlateCheck(claimId: claimId, result: result);
    if (context.mounted) {
      ref.read(staffActionBusyProvider.notifier).state = false;
      if (res is Err) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)?.errorUnknown ?? 'Action failed',
            ),
          ),
        );
      }
    }
  }
}

class _StaffActionBar extends ConsumerWidget {
  const _StaffActionBar({
    required this.claim,
    required this.isBusy,
  });

  final ClaimSummary claim;
  final bool isBusy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    Widget? content;
    if (claim.status == ClaimStatus.awaitingReview) {
      content = AppButton(
        label: l10n?.ad01TakeCaseCta ?? 'Take this case',
        isLoading: isBusy,
        onPressed: () => Pp19TakeCaseDialog.show(context, claim),
      );
    } else if (claim.status == ClaimStatus.underReview) {
      content = Row(
        children: [
          Expanded(
            child: AppButton(
              label: l10n?.ad02ActionRequestInfo ?? 'Request info',
              variant: AppButtonVariant.outlined,
              onPressed: isBusy
                  ? null
                  : () => Pp20RequestInfoSheet.show(context, claim),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AppButton(
              label: l10n?.ad02ActionReject ?? 'Reject',
              variant: AppButtonVariant.outlined,
              onPressed:
                  isBusy ? null : () => Pp21RejectSheet.show(context, claim),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AppButton(
              label: l10n?.ad02ActionApprove ?? 'Approve',
              onPressed:
                  isBusy ? null : () => Pp22ApproveSheet.show(context, claim),
            ),
          ),
        ],
      );
    } else if (claim.status == ClaimStatus.approved) {
      content = AppButton(
        label: l10n?.ad02ActionClose ?? 'Close claim',
        isLoading: isBusy,
        onPressed: () async {
          ref.read(staffActionBusyProvider.notifier).state = true;
          await ref.read(staffDecisionControllerProvider).closeClaim(claim.id);
          if (context.mounted) {
            ref.read(staffActionBusyProvider.notifier).state = false;
          }
        },
      );
    }

    if (content == null) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: content,
      ),
    );
  }
}

class _Ad02Skeleton extends StatelessWidget {
  const _Ad02Skeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: const [
        SkeletonBox(width: double.infinity, height: 80),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(width: double.infinity, height: 180),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(width: double.infinity, height: 80),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(width: double.infinity, height: 140),
      ],
    );
  }
}
