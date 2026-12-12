import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/application/staff_providers.dart';

class Pp21RejectSheet extends ConsumerStatefulWidget {
  const Pp21RejectSheet({required this.claim, super.key});

  final ClaimSummary claim;

  static Future<bool> show(BuildContext context, ClaimSummary claim) async {
    final res = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Pp21RejectSheet(claim: claim),
    );
    return res ?? false;
  }

  @override
  ConsumerState<Pp21RejectSheet> createState() => _Pp21RejectSheetState();
}

class _Pp21RejectSheetState extends ConsumerState<Pp21RejectSheet> {
  String _selectedCode = 'plate_mismatch';
  final TextEditingController _noteController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<(String code, String label)> _reasons(AppLocalizations? l10n) => [
        (
          'policy_not_valid',
          l10n?.pp21ReasonPolicyInvalid ?? 'Policy not valid on the date',
        ),
        (
          'plate_mismatch',
          l10n?.pp21ReasonPlateMismatch ?? 'Plate does not match the photos',
        ),
        (
          'incomplete_documents',
          l10n?.pp21ReasonDocsIncomplete ?? 'Documents still incomplete',
        ),
        (
          'not_covered',
          l10n?.pp21ReasonNotCovered ?? 'Not covered by the policy',
        ),
        (
          'late_declaration',
          l10n?.pp21ReasonLate ?? 'Declared after the deadline',
        ),
        ('other', l10n?.pp21ReasonOther ?? 'Other'),
      ];

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final note = _noteController.text.trim();
    if (note.length < 10) {
      setState(() {
        _errorText =
            l10n?.pp21NoteValidation ?? 'Please enter at least 10 characters.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final res = await ref.read(staffDecisionControllerProvider).rejectClaim(
          claimId: widget.claim.id,
          reasonCode: _selectedCode,
          note: note,
        );
    if (!mounted) return;
    switch (res) {
      case Ok():
        Navigator.of(context).pop(true);
      case Err(:final failure):
        setState(() {
          _isSubmitting = false;
          _errorText = failure is NetworkFailure
              ? (l10n?.errorNetwork ?? 'Network unavailable.')
              : (l10n?.errorUnknown ?? 'Could not reject claim.');
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final reasons = _reasons(l10n);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: BottomSheetScaffold(
        title: l10n?.pp21Title ?? 'Reject claim',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${widget.claim.claimNumber} · '
                      '${widget.claim.driverName}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n?.pp21ReasonHeader ?? 'REASON',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final (code, label) in reasons) ...[
                      _ReasonOptionTile(
                        label: label,
                        selected: _selectedCode == code,
                        onTap: _isSubmitting
                            ? null
                            : () => setState(() => _selectedCode = code),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n?.pp21NoteLabel ?? 'Note for the file (required)',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _noteController,
                      maxLines: 3,
                      maxLength: 600,
                      decoration: InputDecoration(
                        hintText: l10n?.pp21NoteHint ??
                            'At least 10 characters explaining the decision',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: const OutlineInputBorder(
                          borderRadius: AppRadius.borderMd,
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l10n?.pp21Notice ??
                                'The driver is told the decision and the '
                                    'reason.',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorText != null) ...[
                    Text(
                      _errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: l10n?.pp19Cancel ?? 'Cancel',
                          variant: AppButtonVariant.outlined,
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.of(context).pop(false),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          label: l10n?.pp21Confirm ?? 'Reject claim',
                          variant: AppButtonVariant.danger,
                          isLoading: _isSubmitting,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReasonOptionTile extends StatelessWidget {
  const _ReasonOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderMd,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.errorBg : AppColors.surface,
          borderRadius: AppRadius.borderMd,
          border: Border.all(
            color: selected ? AppColors.error : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.error : AppColors.textMuted,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
