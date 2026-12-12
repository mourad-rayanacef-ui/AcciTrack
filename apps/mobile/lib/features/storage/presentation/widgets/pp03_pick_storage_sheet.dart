import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/storage/application/storage_providers.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

class Pp03PickStorageSheet extends ConsumerStatefulWidget {
  const Pp03PickStorageSheet({
    super.key,
    this.slotName = 'Scene photos',
    this.initialType = EvidenceType.scene,
  });

  final String slotName;
  final EvidenceType initialType;

  static Future<List<String>?> show(
    BuildContext context, {
    String slotName = 'Scene photos',
    EvidenceType initialType = EvidenceType.scene,
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Pp03PickStorageSheet(
        slotName: slotName,
        initialType: initialType,
      ),
    );
  }

  @override
  ConsumerState<Pp03PickStorageSheet> createState() =>
      _Pp03PickStorageSheetState();
}

class _Pp03PickStorageSheetState extends ConsumerState<Pp03PickStorageSheet> {
  final Set<String> _selectedIds = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final storageAsync =
        ref.watch(storageItemsByTypeProvider(widget.initialType));
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final thumbCacheWidth = (110 * dpr).round().clamp(160, 400);

    return BottomSheetScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.pp03ChooseTitle ?? 'Choose from My storage',
                        style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ink,
                                ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n?.pp03ForSlot(widget.slotName) ??
                            'For: ${widget.slotName}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.card,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(Icons.close, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0F2B48),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _typeLabel(widget.initialType, l10n),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            SizedBox(
              height: 240,
              child: storageAsync.when(
                loading: () => GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: 6,
                  itemBuilder: (_, __) => const SkeletonBox(
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
                error: (e, _) => Center(
                  child: ErrorView(
                    message: e.toString(),
                    onRetry: () => ref.invalidate(
                      storageItemsByTypeProvider(widget.initialType),
                    ),
                  ),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        l10n?.pp03NoMatchingPhotos ??
                            'No matching photos found in My Storage.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  }

                  return GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final itemWithUsage = items[index];
                      final item = itemWithUsage.item;
                      final isSelected = _selectedIds.contains(item.id);
                      final dateText = DateFormat('dd MMM · HH:mm', 'en')
                          .format(item.capturedAt);

                      return InkWell(
                        key: ValueKey('pick_tile_${item.id}'),
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedIds.remove(item.id);
                            } else {
                              _selectedIds.add(item.id);
                            }
                          });
                        },
                        borderRadius: AppRadius.card,
                        child: ClipRRect(
                          borderRadius: AppRadius.card,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildThumb(item, thumbCacheWidth),
                              PositionedDirectional(
                                top: 6,
                                end: 6,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.blue
                                        : Colors.black.withOpacity(0.4),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          size: 14,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        Colors.black.withOpacity(0.8),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                  child: Text(
                                    dateText,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            Center(
              child: Text(
                l10n?.pp03SelectedNote(_selectedIds.length) ??
                    '${_selectedIds.length} selected · only photos taken in '
                        'AcciTrack are listed',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            AppButton(
              label: l10n?.pp03AttachCount(_selectedIds.length) ??
                  'Attach ${_selectedIds.length} photos',
              onPressed: _selectedIds.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(_selectedIds.toList()),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n?.pp03TakeNewPhoto ?? 'Take a new photo',
              variant: AppButtonVariant.secondary,
              onPressed: () async {
                final captured = await context.push<List<String>>(
                  '/camera?type=${widget.initialType.value}',
                );
                if (context.mounted) {
                  Navigator.of(context).pop(captured);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  Widget _buildThumb(EvidenceItem item, int cacheWidth) {
    if (item.imageBytes != null) {
      return Image.memory(
        item.imageBytes!,
        cacheWidth: cacheWidth,
        fit: BoxFit.cover,
      );
    }
    if (item.thumbPath.isNotEmpty) {
      return Image.file(
        File(item.thumbPath),
        cacheWidth: cacheWidth,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(color: AppColors.border),
      );
    }
    return Container(color: AppColors.border);
  }

  static String _typeLabel(EvidenceType type, AppLocalizations? l10n) {
    return switch (type) {
      EvidenceType.scene => l10n?.dr11FilterScene ?? 'Scene',
      EvidenceType.plate => l10n?.dr11FilterPlate ?? 'Plate',
      EvidenceType.damage => l10n?.dr11FilterDamage ?? 'Damage',
      EvidenceType.constat => l10n?.dr11FilterConstat ?? 'Constat',
      EvidenceType.otherParty => l10n?.dr11FilterOtherParty ?? 'Other party',
      EvidenceType.document => l10n?.dr11FilterDocument ?? 'Document',
      EvidenceType.other => l10n?.dr11FilterOther ?? 'Other',
    };
  }
}
