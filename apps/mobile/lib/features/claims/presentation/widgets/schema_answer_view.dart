import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/form_engine/schema_answer_resolver.dart';

class SchemaAnswerView extends StatelessWidget {
  const SchemaAnswerView({
    required this.answers,
    this.schema,
    this.staffOnly = false,
    super.key,
  });

  final ClaimAnswersBundle? answers;
  final ClaimFormSchema? schema;
  final bool staffOnly;

  static Future<void> showSheet(
    BuildContext context, {
    required ClaimAnswersBundle? answers,
    ClaimFormSchema? schema,
    bool staffOnly = false,
  }) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n?.dr06AnswersTitle ?? 'Claim answers',
                      style: AppTypography.h3,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SchemaAnswerView(
                  answers: answers,
                  schema: schema,
                  staffOnly: staffOnly,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bundle = answers;
    if (bundle == null ||
        (bundle.answers.isEmpty &&
            bundle.groups.isEmpty &&
            (bundle.notes == null || bundle.notes!.isEmpty))) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Center(
          child: Text(
            l10n?.dr06AnswersEmpty ?? 'No submitted answers found.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }

    final localeCode = Localizations.localeOf(context).languageCode;
    final sections = SchemaAnswerResolver.resolve(
      bundle: bundle,
      schema: schema,
      localeCode: localeCode,
      staffOnly: staffOnly,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final sec in sections) ...[
          _AnswerSectionCard(section: sec),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _AnswerSectionCard extends StatelessWidget {
  const _AnswerSectionCard({required this.section});

  final ResolvedAnswerSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.title,
            style: AppTypography.label.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < section.rows.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    section.rows[i].label,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 3,
                  child: Text(
                    section.rows[i].value,
                    textAlign: TextAlign.end,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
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
