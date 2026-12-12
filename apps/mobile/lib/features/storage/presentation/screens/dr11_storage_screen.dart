import 'dart:io';
import 'dart:math' as math;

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
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/security/domain/services/flag_secure_service.dart';
import 'package:mobile/features/storage/application/storage_providers.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/presentation/widgets/pp11_delete_stored_dialog.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

class Dr11StorageScreen extends ConsumerWidget {
  const Dr11StorageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final storageAsync = ref.watch(storageItemsWithUsageProvider);
    final activeFilter = ref.watch(storageFilterProvider);
    final activeVehicleId = ref.watch(storageVehicleFilterProvider);
    final vehiclesAsync = ref.watch(storageVehiclesProvider);
    final isOffline = !ref.watch(isOnlineProvider);

    return FlagSecureScope(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isOffline)
                OfflineBanner(
                  message: l10n?.dr11OfflineBanner ??
                      'Offline mode: showing photos stored on this device',
                ),

              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  top: AppSpacing.lg,
                  bottom: AppSpacing.sm,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.dr11Title ?? 'My storage',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ink,
                                ),
                          ),
                          const SizedBox(height: 2),
                          storageAsync.when(
                            data: (items) => Text(
                              l10n?.dr11PhotoCountSubtitle(items.length) ??
                                  '${items.length} photos · '
                                      'kept on this device',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            loading: () => const SkeletonLine(
                              width: 160,
                            ),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                    _VehicleFilterButton(
                      vehicles: vehiclesAsync.valueOrNull ?? const [],
                      selectedVehicleId: activeVehicleId,
                      allVehiclesLabel: l10n?.dr11AllVehicles ?? 'All vehicles',
                      onSelected: (vehicleId) => ref
                          .read(storageVehicleFilterProvider.notifier)
                          .state = vehicleId,
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: AppRadius.card,
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        color: Color(0xFF1D4ED8),
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n?.dr11StorageNotice ??
                              'Only photos taken in AcciTrack are kept here. '
                                  'They cannot be imported or edited.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF1E40AF),
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterTabPill(
                        label: l10n?.dr11FilterAll ?? 'All',
                        isSelected: activeFilter == null,
                        onTap: () => ref
                            .read(storageFilterProvider.notifier)
                            .state = null,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterTabPill(
                        label: l10n?.dr11FilterScene ?? 'Scene',
                        isSelected: activeFilter == EvidenceType.scene,
                        onTap: () => ref
                            .read(storageFilterProvider.notifier)
                            .state = EvidenceType.scene,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterTabPill(
                        label: l10n?.dr11FilterPlate ?? 'Plate',
                        isSelected: activeFilter == EvidenceType.plate,
                        onTap: () => ref
                            .read(storageFilterProvider.notifier)
                            .state = EvidenceType.plate,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterTabPill(
                        label: l10n?.dr11FilterDamage ?? 'Damage',
                        isSelected: activeFilter == EvidenceType.damage,
                        onTap: () => ref
                            .read(storageFilterProvider.notifier)
                            .state = EvidenceType.damage,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterTabPill(
                        label: l10n?.dr11FilterConstat ?? 'Constat',
                        isSelected: activeFilter == EvidenceType.constat,
                        onTap: () => ref
                            .read(storageFilterProvider.notifier)
                            .state = EvidenceType.constat,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterTabPill(
                        label: l10n?.dr11FilterOtherParty ?? 'Other party',
                        isSelected: activeFilter == EvidenceType.otherParty,
                        onTap: () => ref
                            .read(storageFilterProvider.notifier)
                            .state = EvidenceType.otherParty,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterTabPill(
                        label: l10n?.dr11FilterDocument ?? 'Document',
                        isSelected: activeFilter == EvidenceType.document,
                        onTap: () => ref
                            .read(storageFilterProvider.notifier)
                            .state = EvidenceType.document,
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: storageAsync.when(
                  loading: () => const _Dr11SkeletonGrid(),
                  error: (e, _) => Center(
                    child: ErrorView(
                      message: e.toString(),
                      onRetry: () =>
                          ref.invalidate(storageItemsWithUsageProvider),
                    ),
                  ),
                  data: (items) {
                    if (items.isEmpty) {
                      return _Dr11EmptyView(l10n: l10n);
                    }

                    final expiringItems =
                        items.where((i) => i.daysLeft != null).toList();
                    final expiringCount = expiringItems.length;
                    final minDaysLeft = expiringItems.isEmpty
                        ? 0
                        : expiringItems
                            .map((i) => i.daysLeft!)
                            .reduce(math.min);
                    final dpr = MediaQuery.devicePixelRatioOf(context);
                    final thumbCacheWidth = (120 * dpr).round().clamp(160, 400);

                    return Column(
                      children: [
                        Expanded(
                          child: GridView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.sm,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final itemWithUsage = items[index];
                              return _StorageGridTile(
                                key: ValueKey(
                                  'storage_tile_${itemWithUsage.item.id}',
                                ),
                                itemWithUsage: itemWithUsage,
                                thumbCacheWidth: thumbCacheWidth,
                                l10n: l10n,
                                onTap: () => context.push(
                                  '/storage/${itemWithUsage.item.id}',
                                ),
                                onLongPress: () => _confirmDelete(
                                  context,
                                  ref,
                                  itemWithUsage,
                                ),
                              );
                            },
                          ),
                        ),
                        if (expiringCount > 0)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.xs,
                              bottom: AppSpacing.sm,
                            ),
                            child: Text(
                              l10n?.dr11ExpiringWarning(
                                    expiringCount,
                                    minDaysLeft,
                                  ) ??
                                  '$expiringCount photos will be removed in '
                                      '$minDaysLeft days if unused.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: AppButton(
                  label: l10n?.dr11TakeAPhotoButton ?? 'Take a photo',
                  icon: Icons.camera_alt_rounded,
                  onPressed: () => context.push('/camera'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    EvidenceItemWithUsage record,
  ) {
    Pp11DeleteStoredDialog.show(
      context,
      isUsed: record.isUsed,
      onConfirm: () async {
        await ref
            .read(storageRepositoryProvider)
            .deleteEvidenceItem(record.item.id);
      },
    );
  }
}

class _VehicleFilterButton extends StatelessWidget {
  const _VehicleFilterButton({
    required this.vehicles,
    required this.selectedVehicleId,
    required this.allVehiclesLabel,
    required this.onSelected,
  });

  final List<Vehicle> vehicles;
  final String? selectedVehicleId;
  final String allVehiclesLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final selected =
        vehicles.where((v) => v.id == selectedVehicleId).firstOrNull;
    final label = selected != null ? selected.plate : allVehiclesLabel;

    return PopupMenuButton<String>(
      key: const Key('storage_vehicle_filter'),
      onSelected: (value) {
        onSelected(value.isEmpty ? null : value);
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: '',
          child: Row(
            children: [
              Icon(
                selectedVehicleId == null
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 18,
                color: AppColors.blue,
              ),
              const SizedBox(width: 8),
              Text(allVehiclesLabel),
            ],
          ),
        ),
        for (final v in vehicles)
          PopupMenuItem<String>(
            value: v.id,
            child: Row(
              children: [
                Icon(
                  selectedVehicleId == v.id
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: AppColors.blue,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    '${v.make} ${v.model} · ${v.plate}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selectedVehicleId != null
              ? const Color(0xFF0F2B48)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selectedVehicleId != null
                ? const Color(0xFF0F2B48)
                : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.directions_car_outlined,
              size: 15,
              color: selectedVehicleId != null ? Colors.white : AppColors.ink,
            ),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color:
                      selectedVehicleId != null ? Colors.white : AppColors.ink,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              size: 16,
              color: selectedVehicleId != null ? Colors.white : AppColors.ink,
            ),
          ],
        ),
      ),
    );
  }
}

class _StorageGridTile extends StatelessWidget {
  const _StorageGridTile({
    required this.itemWithUsage,
    required this.thumbCacheWidth,
    required this.l10n,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final EvidenceItemWithUsage itemWithUsage;
  final int thumbCacheWidth;
  final AppLocalizations? l10n;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final item = itemWithUsage.item;
    final dateText =
        DateFormat('dd MMM · HH:mm', 'en').format(item.capturedAt);

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: AppRadius.card,
      child: ClipRRect(
        borderRadius: AppRadius.card,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildThumbImage(item),
            if (itemWithUsage.isUsed)
              PositionedDirectional(
                top: 6,
                end: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    l10n?.dr11BadgeUsed ?? 'Used',
                    style: const TextStyle(
                      color: Color(0xFF166534),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            else if (itemWithUsage.daysLeft != null)
              PositionedDirectional(
                top: 6,
                end: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    l10n?.dr11DaysLeft(itemWithUsage.daysLeft!) ??
                        '${itemWithUsage.daysLeft} days',
                    style: const TextStyle(
                      color: Color(0xFFB45309),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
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
                      Colors.black.withOpacity(0.85),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _typeLabel(item.type, l10n),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      dateText,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbImage(EvidenceItem item) {
    if (item.imageBytes != null) {
      return Image.memory(
        item.imageBytes!,
        cacheWidth: thumbCacheWidth,
        fit: BoxFit.cover,
      );
    }
    if (item.thumbPath.isNotEmpty) {
      return Image.file(
        File(item.thumbPath),
        cacheWidth: thumbCacheWidth,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: Color(0xFF334155),
          child: Icon(Icons.broken_image_outlined, color: Colors.white54),
        ),
      );
    }
    return const ColoredBox(color: Color(0xFF334155));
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

class _Dr11EmptyView extends StatelessWidget {
  const _Dr11EmptyView({required this.l10n});

  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.photo_library_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n?.dr11EmptyTitle ?? 'No stored photos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n?.dr11EmptySubtitle ??
                  'Photos taken in-app will appear here for 30 days.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTabPill extends StatelessWidget {
  const _FilterTabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0F2B48) : AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF0F2B48) : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.ink,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _Dr11SkeletonGrid extends StatelessWidget {
  const _Dr11SkeletonGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 9,
      itemBuilder: (_, __) => const SkeletonBox(
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }
}
