import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/form_engine/schema_answer_resolver.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_formatters.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

class StaffDriverVehicleCard extends StatelessWidget {
  const StaffDriverVehicleCard({
    required this.claim,
    required this.phone,
    this.onCall,
    super.key,
  });

  final ClaimSummary claim;
  final String? phone;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initials = _initials(claim.driverName);
    final subtitleParts = <String>[
      if (phone != null && phone!.trim().isNotEmpty) phone!.toLtrIsolate(),
      if (claim.vehicleLabel.trim().isNotEmpty) claim.vehicleLabel,
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.ink,
            child: Text(
              initials,
              style: AppTypography.label.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(claim.driverName, style: AppTypography.h3),
                if (subtitleParts.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitleParts.join(' · '),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (phone != null && phone!.trim().isNotEmpty && onCall != null)
            IconButton.filledTonal(
              onPressed: onCall,
              tooltip: l10n?.ad02CallDriver ?? 'Call driver',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.blueLight,
                foregroundColor: AppColors.blue,
                minimumSize: const Size(48, 48),
              ),
              icon: const Icon(Icons.phone_outlined),
            ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'D';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

class StaffPlateCompareCard extends StatelessWidget {
  const StaffPlateCompareCard({
    required this.claim,
    required this.platePhoto,
    required this.readOnly,
    required this.isBusy,
    required this.onOpenPlatePhoto,
    required this.onSetPlateCheck,
    super.key,
  });

  final ClaimSummary claim;
  final ClaimEvidenceItem? platePhoto;
  final bool readOnly;
  final bool isBusy;
  final VoidCallback? onOpenPlatePhoto;
  final ValueChanged<String> onSetPlateCheck;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final check = claim.plateCheck;
    final displayPlate =
        VehicleValidators.formatPlateForDisplay(claim.plateKey);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n?.ad02PlateCheckTitle ?? 'Plate check',
                style: AppTypography.h3,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n?.ad02PlateCheckSubtitle ?? 'Compare by eye',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (check != null)
                StatusChip(
                  label: check.result == 'match'
                      ? (l10n?.ad02PlateMatchedBadge ?? 'Plate matches')
                      : (l10n?.ad02PlateMismatchedBadge ??
                          'Plate does not match'),
                  type: check.result == 'match'
                      ? StatusChipType.success
                      : StatusChipType.error,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: AppRadius.borderMd,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.ad02RegisteredInApp ?? 'Registered in the app',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      PlateBadge(plateNumber: displayPlate),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: InkWell(
                  onTap: onOpenPlatePhoto,
                  borderRadius: AppRadius.borderMd,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: const BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: AppRadius.borderMd,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          platePhoto != null
                              ? '${l10n?.ad02PlatePhotoLabel ?? 'Plate photo'}'
                                  ' · ${StaffFormatters.formatTimeHm(
                                  platePhoto!.capturedAt,
                                )}'
                              : (l10n?.ad02PlatePhotoLabel ?? 'Plate photo'),
                          style: AppTypography.caption.copyWith(
                            color: Colors.white70,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            const Icon(
                              Icons.photo_camera_outlined,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n?.ad02ViewAll ?? 'View all',
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (!readOnly) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        isBusy ? null : () => onSetPlateCheck('match'),
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(l10n?.ad02PlateMatches ?? 'Matches'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: check?.result == 'match'
                          ? AppColors.successBg
                          : AppColors.surface,
                      foregroundColor: AppColors.success,
                      side: const BorderSide(color: AppColors.successBorder),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.button,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        isBusy ? null : () => onSetPlateCheck('mismatch'),
                    icon: const Icon(Icons.close, size: 18),
                    label: Text(l10n?.ad02PlateMismatch ?? 'Does not match'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: check?.result == 'mismatch'
                          ? AppColors.errorBg
                          : AppColors.surface,
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.errorBorder),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.button,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class StaffPolicyCard extends StatelessWidget {
  const StaffPolicyCard({
    required this.policyNumber,
    required this.policyStatus,
    required this.readOnly,
    required this.isBusy,
    required this.onConfirmPolicy,
    super.key,
  });

  final String policyNumber;
  final String policyStatus;
  final bool readOnly;
  final bool isBusy;
  final VoidCallback? onConfirmPolicy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (chipLabel, chipType) = switch (policyStatus) {
      'verified' => (
          l10n?.ad02PolicyVerified ?? 'Verified',
          StatusChipType.success,
        ),
      'rejected' => (
          l10n?.ad02PolicyRejected ?? 'Rejected',
          StatusChipType.error,
        ),
      _ => (
          l10n?.ad02PolicyToVerify ?? 'To be verified',
          StatusChipType.warning,
        ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.ad02PolicyTitle(policyNumber) ?? 'Policy $policyNumber',
                  style: AppTypography.label,
                ),
                const SizedBox(height: AppSpacing.xs),
                StatusChip(label: chipLabel, type: chipType),
              ],
            ),
          ),
          if (!readOnly &&
              onConfirmPolicy != null &&
              policyStatus != 'verified')
            SizedBox(
              width: 152,
              child: AppButton(
                label: l10n?.ad02ConfirmPolicy ?? 'Confirm policy',
                isLoading: isBusy,
                height: 44,
                onPressed: onConfirmPolicy,
              ),
            ),
        ],
      ),
    );
  }
}

class StaffDeclaredFactsCard extends StatelessWidget {
  const StaffDeclaredFactsCard({
    required this.answers,
    required this.schema,
    super.key,
  });

  final ClaimAnswersBundle? answers;
  final ClaimFormSchema? schema;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bundle = answers;
    if (bundle == null) return const SizedBox.shrink();
    final localeCode = Localizations.localeOf(context).languageCode;
    final sections = SchemaAnswerResolver.resolve(
      bundle: bundle,
      schema: schema,
      localeCode: localeCode,
      staffOnly: true,
    );
    if (sections.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n?.ad02DeclaredFacts ?? 'Declared facts',
            style: AppTypography.h3,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final sec in sections) ...[
            Text(
              sec.title,
              style: AppTypography.label.copyWith(color: AppColors.blue),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final row in sec.rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        row.label,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      flex: 3,
                      child: Text(
                        row.value,
                        textAlign: TextAlign.end,
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class StaffInfoResponsesCard extends StatelessWidget {
  const StaffInfoResponsesCard({required this.items, super.key});

  final List<ClaimInfoResponseItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.successBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.ad02InfoResponsesTitle ?? 'Driver responses',
            style: AppTypography.label.copyWith(color: AppColors.success),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final item in items) ...[
            Text(item.label, style: AppTypography.caption),
            Text(
              item.text ??
                  (item.evidenceId != null
                      ? 'Photo attached (${item.evidenceId})'
                      : '-'),
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class StaffTimelineCard extends StatelessWidget {
  const StaffTimelineCard({required this.events, super.key});

  final List<ClaimEvent> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n?.ad02TimelineTitle ?? 'Timeline', style: AppTypography.h3),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < events.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: const BoxDecoration(
                      color: AppColors.blue,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          events[i].type.replaceAll('_', ' '),
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${StaffFormatters.formatShortDateTime(events[i].at)}'
                          ' · ${events[i].actorRole}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
