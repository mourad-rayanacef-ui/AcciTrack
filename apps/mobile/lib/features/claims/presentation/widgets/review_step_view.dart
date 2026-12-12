import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/remote_config/local_remote_config_service.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/signature_pad.dart';

class ReviewStepView extends StatelessWidget {
  const ReviewStepView({
    required this.draft,
    required this.onEditStep,
    required this.onDeclarationChanged,
    required this.onSignatureChanged,
    this.declarationText,
    this.errors = const {},
    super.key,
  });

  final ClaimDraft draft;
  final ValueChanged<int> onEditStep;
  final ValueChanged<bool> onDeclarationChanged;
  final ValueChanged<Map<String, dynamic>?> onSignatureChanged;
  final String? declarationText;
  final Map<String, String> errors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final answers = draft.answers;
    final isHitAndRun = answers['no_other_vehicle'] == true;
    final totalEvidence = draft.evidenceSlots.values.fold<int>(
      0,
      (acc, list) => acc + list.length,
    );

    final loc = answers['accident_location'];
    final locAddress = loc is Map ? loc['address']?.toString() : null;
    final injuredCount = draft.groups['injured']?.length ?? 0;
    final witnessCount = draft.groups['witnesses']?.length ?? 0;
    final notesText = answers['additional_notes']?.toString() ?? '';

    final reviewSections = [
      _ReviewRowData(
        step: 1,
        title: 'Vehicle',
        summary: '${answers['vehicle'] ?? 'Primary vehicle'} '
            '(Side ${answers['party_side'] ?? 'A'})',
      ),
      _ReviewRowData(
        step: 2,
        title: 'Accident',
        summary: '${answers['accident_at'] ?? 'Time recorded'} · '
            '${locAddress ?? 'Location set'}'
            '${witnessCount > 0 ? ' · $witnessCount witnesses' : ''}',
      ),
      _ReviewRowData(
        step: 3,
        title: 'Insured & Driver',
        summary: answers['driver_is_insured'] == true
            ? '${answers['insured_name'] ?? 'Insured'} (driver is insured)'
            : '${answers['driver_name'] ?? 'Third-party driver'}',
      ),
      _ReviewRowData(
        step: 4,
        title: 'Other vehicle',
        summary: isHitAndRun
            ? 'No other vehicle identified (Hit-and-run)'
            : '${answers['other_make_type'] ?? 'Declared'} '
                '${answers['other_plate'] ?? ''}'.trim(),
      ),
      _ReviewRowData(
        step: 5,
        title: 'Circumstances',
        summary: '${(answers['circumstances'] as List?)?.length ?? 0} '
            'circumstances checked',
      ),
      _ReviewRowData(
        step: 6,
        title: 'Sketch & impact',
        summary: _impactSummary(answers['impact_point'], answers['sketch']),
      ),
      _ReviewRowData(
        step: 7,
        title: 'Police & injuries',
        summary: answers['injuries'] == true
            ? 'Injuries reported ($injuredCount)'
            : 'No injuries · Police/Gendarmerie noted',
      ),
      _ReviewRowData(
        step: 8,
        title: 'Inspection',
        summary: '${answers['inspection_place'] ?? 'Inspection'} · '
            '${answers['inspection_at'] ?? 'Scheduled'}',
      ),
      _ReviewRowData(
        step: 9,
        title: 'Photos & documents',
        summary: '$totalEvidence evidence items attached',
      ),
      _ReviewRowData(
        step: 10,
        title: 'Notes',
        summary: notesText.isNotEmpty ? notesText : 'None',
      ),
    ];

    final effectiveDeclaration = (declarationText?.trim().isNotEmpty ?? false)
        ? declarationText!
        : const LocalRemoteConfigService().claimDeclarationText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n?.pp01Step11Subtitle ??
              'Check everything. You can still edit any step.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.warningSurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.warningLight),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.schedule,
                color: AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Statutory deadline: Joint accident reports must be filed '
                  'within 7 calendar days of the accident date (Ordinance 95/07).',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.warningDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        Text(
          l10n?.pp01Step11SummaryTitle ?? 'Summary of answers',
          style: AppTypography.h4,
        ),
        const SizedBox(height: AppSpacing.sm),

        for (final row in reviewSections) ...[
          _buildSummaryCard(
            row,
            editLabel: l10n?.pp01Step11Edit ?? 'Edit',
          ),
          const SizedBox(height: AppSpacing.xs),
        ],

        const SizedBox(height: AppSpacing.lg),

        Material(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(
              color: errors.containsKey('declaration')
                  ? AppColors.error
                  : AppColors.border,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  key: const ValueKey('pp01_declaration_checkbox'),
                  value: draft.declarationAccepted,
                  onChanged: (val) => onDeclarationChanged(val ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    effectiveDeclaration,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (errors.containsKey('declaration')) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    errors['declaration']!,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),

        Text(
          l10n?.pp01Step11SignatureTitle ?? 'Driver signature',
          style: AppTypography.h4,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n?.pp01Step11SignatureSubtitle ??
              'Sign below using your finger. This signature will be affixed '
                  'to your joint accident declaration.',
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SignaturePad(
          initialData: draft.signatureData ??
              (draft.signatureStrokes.isNotEmpty
                  ? draft.signatureStrokes
                  : null),
          onChanged: onSignatureChanged,
        ),
        if (errors.containsKey('signature')) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errors['signature']!,
            style: AppTypography.caption.copyWith(
              color: AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  String _impactSummary(Object? impact, Object? sketch) {
    final zone = impact is Map ? impact['zone']?.toString() : null;
    final hasSketch = sketch is Map && sketch.isNotEmpty;
    if (zone != null && hasSketch) return 'Impact: $zone · Sketch added';
    if (zone != null) return 'Impact: $zone';
    if (hasSketch) return 'Sketch added';
    return 'Not specified';
  }

  Widget _buildSummaryCard(
    _ReviewRowData row, {
    required String editLabel,
  }) {
    return Container(
      key: ValueKey('review_step_row_${row.step}'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceHover,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Text(
              '${row.step}',
              style: AppTypography.caption.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.title,
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  row.summary,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton(
            key: ValueKey('review_edit_step_${row.step}'),
            onPressed: () => onEditStep(row.step),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              minimumSize: const Size(40, 32),
            ),
            child: Text(editLabel),
          ),
        ],
      ),
    );
  }
}

class _ReviewRowData {
  const _ReviewRowData({
    required this.step,
    required this.title,
    required this.summary,
  });

  final int step;
  final String title;
  final String summary;
}
