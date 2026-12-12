import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/reference/domain/entities/branch.dart';
import 'package:mobile/features/staff/application/staff_providers.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';

class Pp22ApproveSheet extends ConsumerStatefulWidget {
  const Pp22ApproveSheet({required this.claim, super.key});

  final ClaimSummary claim;

  static Future<bool> show(BuildContext context, ClaimSummary claim) async {
    final res = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Pp22ApproveSheet(claim: claim),
    );
    return res ?? false;
  }

  @override
  ConsumerState<Pp22ApproveSheet> createState() => _Pp22ApproveSheetState();
}

class _Pp22ApproveSheetState extends ConsumerState<Pp22ApproveSheet> {
  String? _selectedBranchId;
  late DateTime _selectedDate;
  int _selectedSlotIndex = 0;
  final Set<String> _selectedDocs = {
    'Signed paper constat',
    'Driving licence',
    'Registration card',
    'Insurance certificate',
  };
  final TextEditingController _instructionsController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorText;

  static const _slots = [
    (label: '09:00–12:00', startHour: 9, endHour: 12),
    (label: '12:00–15:00', startHour: 12, endHour: 15),
    (label: '15:00–16:00', startHour: 15, endHour: 16),
  ];

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider).now();
    _selectedDate = DateTime(now.year, now.month, now.day).add(
      const Duration(days: 2),
    );
    _selectedBranchId =
        widget.claim.branchId.isNotEmpty ? widget.claim.branchId : null;
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = ref.read(clockProvider).now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year, now.month, now.day).add(
        const Duration(days: 60),
      ),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit(List<Branch> branches) async {
    final l10n = AppLocalizations.of(context);
    final branchId = _selectedBranchId ??
        (branches.isNotEmpty ? branches.first.id : widget.claim.branchId);
    if (branchId.isEmpty) {
      setState(() {
        _errorText = l10n?.errorValidation ?? 'Please choose a branch.';
      });
      return;
    }

    final slot = _slots[_selectedSlotIndex];
    final windowStart = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      slot.startHour,
    );
    final windowEnd = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      slot.endHour,
    );

    final rawAmount = _amountController.text.trim();
    final parsedAmount = rawAmount.isEmpty ? null : int.tryParse(rawAmount);
    if (rawAmount.isNotEmpty && (parsedAmount == null || parsedAmount <= 0)) {
      setState(() {
        _errorText = l10n?.errorValidation ?? 'Invalid DZD amount.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final instructions = _instructionsController.text.trim();
    final res = await ref.read(staffDecisionControllerProvider).approveClaim(
          claimId: widget.claim.id,
          officeVisit: ApproveVisitInput(
            branchId: branchId,
            windowStart: windowStart,
            windowEnd: windowEnd,
            documents: _selectedDocs.toList(growable: false),
            instructions: instructions.isEmpty ? null : instructions,
            approvedAmountDzd: parsedAmount,
          ),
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
              : (l10n?.errorUnknown ?? 'Could not approve claim.');
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final branchesAsync = ref.watch(
      branchesByInsurerProvider(widget.claim.insurerId),
    );
    final branches = branchesAsync.valueOrNull ?? const <Branch>[];
    final activeBranchId = branches.any((b) => b.id == _selectedBranchId)
        ? _selectedBranchId
        : (branches.isNotEmpty ? branches.first.id : null);

    final docLabels = <(String key, String label)>[
      ('Signed paper constat', l10n?.pp22DocConstat ?? 'Signed paper constat'),
      ('Driving licence', l10n?.pp22DocLicence ?? 'Driving licence'),
      (
        'Registration card',
        l10n?.pp22DocRegistration ?? 'Registration card',
      ),
      (
        'Insurance certificate',
        l10n?.pp22DocInsurance ?? 'Insurance certificate',
      ),
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: BottomSheetScaffold(
        title: l10n?.pp22Title ?? 'Approve and schedule visit',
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
                      l10n?.pp22BranchLabel ?? 'Branch',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    DropdownButtonFormField<String>(
                      initialValue: activeBranchId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.borderMd,
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                      ),
                      items: [
                        for (final b in branches)
                          DropdownMenuItem(
                            value: b.id,
                            child: Text(
                              b.address != null
                                  ? '${b.name} · ${b.address}'
                                  : b.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: _isSubmitting
                          ? null
                          : (val) => setState(() => _selectedBranchId = val),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n?.pp22DateLabel ?? 'Date',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    InkWell(
                      onTap: _isSubmitting ? null : _pickDate,
                      borderRadius: AppRadius.borderMd,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        alignment: AlignmentDirectional.centerStart,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.borderMd,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          '${_selectedDate.day}/${_selectedDate.month}/'
                          '${_selectedDate.year}',
                          style: AppTypography.body,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      children: [
                        for (var i = 0; i < _slots.length; i++)
                          ChoiceChip(
                            label: Text(_slots[i].label),
                            selected: _selectedSlotIndex == i,
                            onSelected: _isSubmitting
                                ? null
                                : (_) =>
                                    setState(() => _selectedSlotIndex = i),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: AppRadius.borderMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.pp22DocumentsLabel ?? 'Documents to bring',
                              style: AppTypography.label,
                            ),
                            for (final (key, label) in docLabels)
                              CheckboxListTile(
                                value: _selectedDocs.contains(key),
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                title: Text(
                                  label,
                                  style: AppTypography.bodySmall,
                                ),
                                onChanged: _isSubmitting
                                    ? null
                                    : (checked) => setState(() {
                                          if (checked ?? false) {
                                            _selectedDocs.add(key);
                                          } else {
                                            _selectedDocs.remove(key);
                                          }
                                        }),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n?.pp22InstructionsLabel ?? 'Instructions (optional)',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _instructionsController,
                      maxLines: 2,
                      maxLength: 400,
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.borderMd,
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n?.pp22AmountLabel ??
                          'Amount for the file (optional, DZD)',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        hintText: '85000',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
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
                            l10n?.pp22RecordedOnly ??
                                'Recorded only. No money moves in the app.',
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
                          label: l10n?.pp22Confirm ?? 'Approve and notify',
                          isLoading: _isSubmitting,
                          onPressed: () => _submit(branches),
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
