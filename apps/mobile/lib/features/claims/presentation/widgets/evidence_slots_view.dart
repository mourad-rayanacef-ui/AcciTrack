import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/form_engine/condition_evaluator.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

class EvidenceSlotsView extends StatelessWidget {
  const EvidenceSlotsView({
    required this.draft,
    required this.onAddEvidence,
    required this.onRemoveEvidence,
    required this.onPickStorage,
    required this.onCameraTap,
    this.schema,
    this.evidenceItemsById = const {},
    this.errors = const {},
    super.key,
  });

  final ClaimDraft draft;
  final Map<String, dynamic>? schema;
  final Map<String, EvidenceItem> evidenceItemsById;
  final void Function(String slotKey, String evidenceId) onAddEvidence;
  final void Function(String slotKey, String evidenceId) onRemoveEvidence;
  final Future<List<String>?> Function(
    BuildContext context,
    String slotName,
    EvidenceType type,
  ) onPickStorage;
  final Future<List<String>?> Function(
    BuildContext context,
    String slotKey,
    EvidenceType type,
  ) onCameraTap;
  final Map<String, String> errors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final parsed = schema != null ? ClaimFormSchema.fromJson(schema!) : null;
    final visibleSlots = parsed == null
        ? const <FormItem>[]
        : parsed
            .evidenceStepSlots()
            .where(
              (s) => ConditionEvaluator.isVisible(s.visibleIf, draft.answers),
            )
            .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n?.pp01Step9Subtitle ??
              'Take them here, or choose ones from My storage.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final slot in visibleSlots) ...[
          _EvidenceSlotCard(
            slot: slot,
            localeCode: localeCode,
            attachedIds: draft.evidenceSlots[slot.key] ?? const [],
            evidenceItemsById: evidenceItemsById,
            errorText: errors[slot.key],
            onCameraTap: () => _handleCamera(context, slot),
            onStorageTap: () => _handleStorage(context, slot, localeCode),
            onRemoveEvidence: (id) => onRemoveEvidence(slot.key, id),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Future<void> _handleCamera(BuildContext context, FormItem slot) async {
    final type = EvidenceType.fromValue(slot.evidenceType ?? 'document');
    final captured = await onCameraTap(context, slot.key, type);
    if (captured == null || captured.isEmpty) return;
    for (final id in captured) {
      onAddEvidence(slot.key, id);
    }
  }

  Future<void> _handleStorage(
    BuildContext context,
    FormItem slot,
    String localeCode,
  ) async {
    final type = EvidenceType.fromValue(slot.evidenceType ?? 'document');
    final title = slot.label.resolve(localeCode);
    final picked = await onPickStorage(
      context,
      title.isNotEmpty ? title : slot.key,
      type,
    );
    if (picked == null || picked.isEmpty) return;
    for (final id in picked) {
      onAddEvidence(slot.key, id);
    }
  }
}

class _EvidenceSlotCard extends StatelessWidget {
  const _EvidenceSlotCard({
    required this.slot,
    required this.localeCode,
    required this.attachedIds,
    required this.evidenceItemsById,
    required this.onCameraTap,
    required this.onStorageTap,
    required this.onRemoveEvidence,
    this.errorText,
  });

  final FormItem slot;
  final String localeCode;
  final List<String> attachedIds;
  final Map<String, EvidenceItem> evidenceItemsById;
  final VoidCallback onCameraTap;
  final VoidCallback onStorageTap;
  final ValueChanged<String> onRemoveEvidence;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = slot.label.resolve(localeCode);
    final hint = slot.hint.resolve(localeCode);
    final min = slot.min ?? (slot.required ? 1 : 0);
    final max = slot.max ?? 10;
    final count = attachedIds.length;
    final isRequired = slot.required || min > 0;
    final isSatisfied = count >= min;
    final atMax = count >= max;
    final firstItem =
        attachedIds.isNotEmpty ? evidenceItemsById[attachedIds.first] : null;

    return Container(
      key: ValueKey('evidence_slot_${slot.key}'),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: errorText != null
              ? AppColors.error
              : (isRequired && !isSatisfied)
                  ? AppColors.warning
                  : AppColors.border,
          width: errorText != null || (isRequired && !isSatisfied) ? 1.5 : 1.0,
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _SlotThumbnail(item: firstItem),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isNotEmpty ? title : slot.key,
                      style: AppTypography.h4,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _subtitleText(
                        l10n,
                        count,
                        min,
                        max,
                        isRequired,
                        isSatisfied,
                        hint,
                      ),
                      style: AppTypography.caption.copyWith(
                        color: isSatisfied && count > 0
                            ? AppColors.success
                            : (isRequired && !isSatisfied)
                                ? AppColors.warningDark
                                : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              StatusChip(
                label: isRequired && !isSatisfied
                    ? (l10n?.pp01SlotRequiredChip(count, min) ??
                        'Required ($count/$min)')
                    : '$count / $max',
                type: isSatisfied && count > 0
                    ? StatusChipType.success
                    : isRequired && !isSatisfied
                        ? StatusChipType.warning
                        : StatusChipType.neutral,
              ),
            ],
          ),
          if (errorText != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              errorText!,
              style: AppTypography.caption.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (attachedIds.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final id in attachedIds)
                  _AttachedChip(
                    id: id,
                    item: evidenceItemsById[id],
                    onRemove: () => onRemoveEvidence(id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: ValueKey('slot_camera_${slot.key}'),
                  onPressed: atMax ? null : onCameraTap,
                  icon: const Icon(Icons.camera_alt_outlined, size: 16),
                  label: Text(l10n?.pp01Camera ?? 'Camera'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  key: ValueKey('slot_storage_${slot.key}'),
                  onPressed: atMax ? null : onStorageTap,
                  icon: const Icon(Icons.folder_open_outlined, size: 16),
                  label: Text(l10n?.pp01MyStorage ?? 'My Storage'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _subtitleText(
    AppLocalizations? l10n,
    int count,
    int min,
    int max,
    bool isRequired,
    bool isSatisfied,
    String hint,
  ) {
    if (isSatisfied && count > 0) {
      return l10n?.pp01SlotDone(count, max) ?? 'Done · $count / $max';
    }
    if (isRequired && min > 0) {
      return l10n?.pp01SlotAddedProgress(count, min) ??
          '$count added · at least $min';
    }
    if (hint.isNotEmpty) return hint;
    return l10n?.pp01SlotOptional(count, max) ?? '$count / $max · optional';
  }
}

class _SlotThumbnail extends StatelessWidget {
  const _SlotThumbnail({this.item});

  final EvidenceItem? item;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = (48 * dpr).round().clamp(64, 160);
    Widget inner;

    final bytes = item?.imageBytes;
    final path = item?.thumbPath;
    if (bytes != null && bytes.isNotEmpty) {
      inner = Image.memory(
        bytes,
        fit: BoxFit.cover,
        cacheWidth: cacheW,
      );
    } else if (path != null && path.isNotEmpty && File(path).existsSync()) {
      inner = Image.file(
        File(path),
        fit: BoxFit.cover,
        cacheWidth: cacheW,
      );
    } else {
      inner = Icon(
        item != null ? Icons.photo : Icons.add_photo_alternate_outlined,
        color: item != null ? AppColors.primary : AppColors.textTertiary,
        size: 22,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        width: 48,
        height: 48,
        color: AppColors.surfaceHover,
        child: inner,
      ),
    );
  }
}

class _AttachedChip extends StatelessWidget {
  const _AttachedChip({
    required this.id,
    required this.onRemove,
    this.item,
  });

  final String id;
  final EvidenceItem? item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final shortId = id.length > 12 ? '...${id.substring(id.length - 8)}' : id;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceHover,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            item != null ? Icons.check_circle_outline : Icons.image_outlined,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(shortId, style: AppTypography.caption),
          const SizedBox(width: AppSpacing.xs),
          InkWell(
            key: ValueKey('remove_evidence_$id'),
            onTap: onRemove,
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(
                Icons.close,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
