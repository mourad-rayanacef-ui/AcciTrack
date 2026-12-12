import 'package:flutter/material.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/status_chip.dart';

class StepSlotRow extends StatelessWidget {
  const StepSlotRow({
    required this.slotKey,
    required this.title,
    required this.attachedIds,
    required this.min,
    required this.max,
    required this.onCameraTap,
    required this.onPickStorageTap,
    required this.onRemoveEvidence,
    this.subtitle,
    this.errorMessage,
    super.key,
  });

  final String slotKey;
  final String title;
  final String? subtitle;
  final List<String> attachedIds;
  final int min;
  final int max;
  final VoidCallback onCameraTap;
  final VoidCallback onPickStorageTap;
  final ValueChanged<String> onRemoveEvidence;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final count = attachedIds.length;
    final satisfied = count >= min;
    final atMax = count >= max;

    return Container(
      key: ValueKey('step_slot_$slotKey'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: errorMessage != null
              ? AppColors.error
              : satisfied
                  ? AppColors.border
                  : AppColors.warning,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: satisfied
                      ? AppColors.successSurface
                      : AppColors.surfaceHover,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  satisfied ? Icons.check_circle_outline : Icons.photo_camera,
                  color: satisfied
                      ? AppColors.success
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.h4),
                    Text(
                      satisfied
                          ? 'Done · $count / $max'
                          : (subtitle ?? 'Required ($count/$min)'),
                      style: AppTypography.caption.copyWith(
                        color: satisfied
                            ? AppColors.success
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              StatusChip(
                label: '$count/$max',
                type:
                    satisfied ? StatusChipType.success : StatusChipType.neutral,
              ),
            ],
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              errorMessage!,
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
          ],
          if (attachedIds.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final id in attachedIds)
                  Chip(
                    label: Text(
                      id.length > 10
                          ? '...${id.substring(id.length - 6)}'
                          : id,
                      style: AppTypography.caption,
                    ),
                    onDeleted: () => onRemoveEvidence(id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: atMax ? null : onCameraTap,
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: atMax ? null : onPickStorageTap,
                  icon: const Icon(Icons.folder_open_outlined, size: 18),
                  label: const Text('My Storage'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
