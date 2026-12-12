import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/connectivity/connectivity_providers.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/storage/application/storage_providers.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/presentation/widgets/pp11_delete_stored_dialog.dart';

class Dr12StorageItemScreen extends ConsumerWidget {
  const Dr12StorageItemScreen({
    required this.itemId,
    super.key,
  });

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final itemAsync = ref.watch(storageItemDetailProvider(itemId));
    final isOffline = !ref.watch(isOnlineProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (isOffline)
              OfflineBanner(
                message: l10n?.dr11OfflineBanner ??
                    'Offline mode: showing photos stored on this device',
              ),
            Expanded(
              child: itemAsync.when(
                loading: () => const _Dr12SkeletonView(),
                error: (e, _) => Center(
                  child: ErrorView(
                    message: e.toString(),
                    onRetry: () =>
                        ref.refresh(storageItemDetailProvider(itemId)),
                  ),
                ),
                data: (itemWithUsage) {
                  if (itemWithUsage == null) {
                    return Center(
                      child: Text(
                        l10n?.pp03NoMatchingPhotos ?? 'Photo not found.',
                      ),
                    );
                  }

                  final item = itemWithUsage.item;
                  final isUsed = itemWithUsage.isUsed;
                  final vehicle = itemWithUsage.vehicle;
                  final placeText = _formatPlace(item, l10n);
                  final capturedLabel = DateFormat('dd MMM yyyy · HH:mm', 'en')
                      .format(item.capturedAt);

                  return Column(
                    children: [

                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/storage');
                                }
                              },
                              icon: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: AppRadius.card,
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 18,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _screenTitle(item.type, l10n),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.ink,
                                    ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: AppRadius.card,
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: const Icon(
                                  Icons.more_horiz_rounded,
                                  color: AppColors.ink,
                                  size: 18,
                                ),
                              ),
                              onSelected: (val) {
                                if (val == 'delete') {
                                  _confirmDelete(
                                    context,
                                    ref,
                                    item.id,
                                    isUsed: isUsed,
                                  );
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.delete_outline_rounded,
                                        color: Color(0xFFDC2626),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l10n?.dr12ActionDelete ??
                                            'Delete photo',
                                        style: const TextStyle(
                                          color: Color(0xFFDC2626),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          children: [

                            ClipRRect(
                              borderRadius: AppRadius.card,
                              child: Stack(
                                children: [
                                  Container(
                                    height: 260,
                                    width: double.infinity,
                                    color: const Color(0xFF334155),
                                    child: _buildFullImage(item),
                                  ),
                                  Positioned(
                                    left: AppSpacing.md,
                                    bottom: AppSpacing.md,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.7),
                                        borderRadius: AppRadius.card,
                                      ),
                                      child: Text(
                                        capturedLabel,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),

                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: AppRadius.card,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                children: [
                                  _MetaRow(
                                    label: l10n?.dr12FieldType ?? 'Type',
                                    value: _typeDisplayName(item.type, l10n),
                                  ),
                                  const Divider(
                                    color: AppColors.border,
                                    height: 24,
                                  ),
                                  _MetaRow(
                                    label: l10n?.dr12FieldVehicle ?? 'Vehicle',
                                    value: vehicle != null
                                        ? '${vehicle.make} ${vehicle.model}'
                                        : '—',
                                  ),
                                  const Divider(
                                    color: AppColors.border,
                                    height: 24,
                                  ),
                                  _MetaRow(
                                    label: l10n?.dr12FieldPlate ?? 'Plate',
                                    customWidget: vehicle != null
                                        ? PlateBadge(
                                            plateNumber: vehicle.plate,
                                          )
                                        : const Text(
                                            '—',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.ink,
                                            ),
                                          ),
                                  ),
                                  const Divider(
                                    color: AppColors.border,
                                    height: 24,
                                  ),
                                  _MetaRow(
                                    label: l10n?.dr12FieldPlace ?? 'Place',
                                    value: placeText,
                                  ),
                                  const Divider(
                                    color: AppColors.border,
                                    height: 24,
                                  ),
                                  _MetaRow(
                                    label: l10n?.dr12FieldStatus ?? 'Status',
                                    customWidget: StatusChip(
                                      label: isUsed
                                          ? (l10n?.dr12StatusUsed ??
                                              'Used in a claim')
                                          : (l10n?.dr12StatusNotUsed ??
                                              'Not used in a claim'),
                                      type: isUsed
                                          ? StatusChipType.success
                                          : StatusChipType.neutral,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),

                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.verified_outlined,
                                  color: Color(0xFF16A34A),
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    l10n?.dr12IntegrityNote ??
                                        'Original photo. Time and place were '
                                            'recorded by the app and cannot be '
                                            'changed.',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      height: 1.35,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppButton(
                              label:
                                  l10n?.dr12ActionAttach ?? 'Attach to a claim',
                              onPressed: () => context.push('/claims'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppButton(
                              label: l10n?.dr12ActionDelete ?? 'Delete photo',
                              variant: AppButtonVariant.danger,
                              onPressed: () => _confirmDelete(
                                context,
                                ref,
                                item.id,
                                isUsed: isUsed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullImage(EvidenceItem item) {
    if (item.imageBytes != null) {
      return Image.memory(
        item.imageBytes!,
        fit: BoxFit.cover,
      );
    }
    if (item.webpPath.isNotEmpty) {
      return Image.file(
        File(item.webpPath),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.broken_image_outlined,
          size: 64,
          color: Colors.white54,
        ),
      );
    }
    return const Icon(
      Icons.image,
      size: 64,
      color: Colors.white54,
    );
  }

  String _formatPlace(EvidenceItem item, AppLocalizations? l10n) {
    if (item.lat == null || item.lng == null) {
      return l10n?.dr13GpsUnavailable ?? 'GPS unavailable';
    }
    final latStr = item.lat!.toStringAsFixed(4);
    final lngStr = item.lng!.toStringAsFixed(4);
    final accSuffix =
        item.accuracyM != null ? ' · ±${item.accuracyM!.round()} m' : '';
    return '$latStr, $lngStr$accSuffix';
  }

  String _screenTitle(EvidenceType type, AppLocalizations? l10n) {
    return switch (type) {
      EvidenceType.scene => l10n?.dr12ScenePhoto ?? 'Scene photo',
      EvidenceType.plate => l10n?.dr13TitlePlate ?? 'Plate close-up',
      EvidenceType.document => l10n?.dr13TitleDocument ?? 'Document photo',
      _ => l10n?.dr12Title ?? 'Photo Details',
    };
  }

  String _typeDisplayName(EvidenceType type, AppLocalizations? l10n) {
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

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String id, {
    required bool isUsed,
  }) {
    Pp11DeleteStoredDialog.show(
      context,
      isUsed: isUsed,
      onConfirm: () async {
        final repo = ref.read(storageRepositoryProvider);
        await repo.deleteEvidenceItem(id);
        ref.invalidate(storageItemsWithUsageProvider);
        if (context.mounted) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/storage');
          }
        }
      },
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    this.value,
    this.customWidget,
  });

  final String label;
  final String? value;
  final Widget? customWidget;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        if (customWidget != null)
          Flexible(child: customWidget!)
        else if (value != null)
          Flexible(
            child: Text(
              value!,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}

class _Dr12SkeletonView extends StatelessWidget {
  const _Dr12SkeletonView();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          SkeletonBox(width: double.infinity, height: 260),
          SizedBox(height: AppSpacing.lg),
          SkeletonBox(width: double.infinity, height: 200),
        ],
      ),
    );
  }
}
