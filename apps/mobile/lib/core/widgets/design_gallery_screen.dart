import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';
import 'package:mobile/core/widgets/empty_state.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/evidence_tile.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/core/widgets/stepper_timeline.dart';

class DesignGalleryScreen extends ConsumerStatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  ConsumerState<DesignGalleryScreen> createState() =>
      _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends ConsumerState<DesignGalleryScreen> {
  final _textController = TextEditingController(text: 'Sample input');

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _showBottomSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BottomSheetScaffold(
        title: 'Bottom Sheet Preview',
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('This is a BottomSheetScaffold design-system modal.'),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Dismiss',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeControllerProvider);
    final isArabic = locale.languageCode == 'ar';
    final dirText = isArabic ? 'RTL' : 'LTR';
    final langText = locale.languageCode.toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.galleryTitle),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: (code) {
              ref
                  .read(localeControllerProvider.notifier)
                  .setLocale(Locale(code));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'ar', child: Text('العربية (RTL)')),
              const PopupMenuItem(value: 'fr', child: Text('Français (LTR)')),
              const PopupMenuItem(value: 'en', child: Text('English (LTR)')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [

          const OfflineBanner(),
          const SizedBox(height: AppSpacing.lg),

          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.blue),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Locale: $langText ($dirText)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle(l10n.galleryButtons),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Primary Button',
            onPressed: () {},
            icon: Icons.check,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Outlined Button',
            variant: AppButtonVariant.outlined,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Danger Button',
            variant: AppButtonVariant.danger,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          const AppButton(
            label: 'Loading Button',
            isLoading: true,
          ),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle(l10n.galleryFields),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: 'License Plate Input',
            hint: 'e.g. 12345 116 16',
            controller: _textController,
            prefixIcon: const Icon(Icons.directions_car),
          ),
          const SizedBox(height: AppSpacing.sm),
          const AppTextField(
            label: 'Field with Error',
            hint: 'Enter value',
            errorText: 'This field is required',
          ),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle(l10n.galleryPlates),
          const SizedBox(height: AppSpacing.sm),
          const Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              PlateBadge(plateNumber: '00123 120 16'),
              PlateBadge(plateNumber: '14520 216 31', isCommercial: true),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle(l10n.galleryChips),
          const SizedBox(height: AppSpacing.sm),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusChip(label: 'Draft', type: StatusChipType.neutral),
              StatusChip(label: 'Submitted'),
              StatusChip(label: 'Approved', type: StatusChipType.success),
              StatusChip(
                label: 'Action Required',
                type: StatusChipType.warning,
              ),
              StatusChip(label: 'Rejected', type: StatusChipType.error),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle(l10n.galleryTimeline),
          const SizedBox(height: AppSpacing.sm),
          const StepperTimeline(totalSteps: 11, currentStep: 4),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle('Evidence Tile'),
          const SizedBox(height: AppSpacing.sm),
          EvidenceTile(
            title: 'Front Impact Angle',
            subtitle: 'Photo 1 of 5',
            timestamp: '14:32:05',
            hasGps: true,
            isCaptured: true,
            onTap: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          EvidenceTile(
            title: 'Rear Right Side',
            subtitle: 'Required photo',
            onTap: () {},
          ),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle(l10n.gallerySkeletons),
          const SizedBox(height: AppSpacing.sm),
          const Card(
            child: Column(
              children: [
                SkeletonListTile(),
                Divider(),
                SkeletonListTile(),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle('Modal Bottom Sheet'),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Open Bottom Sheet',
            variant: AppButtonVariant.outlined,
            onPressed: _showBottomSheet,
            icon: Icons.open_in_new,
          ),
          const SizedBox(height: AppSpacing.xl),

          _sectionTitle(l10n.galleryStates),
          const SizedBox(height: AppSpacing.sm),
          const Card(
            child: EmptyState(
              title: 'No claims found',
              subtitle: 'Start a new declaration to see it here.',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ErrorView(
              message: 'Failed to synchronize with server.',
              onRetry: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.ink,
      ),
    );
  }
}
