import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

class Pp10DeleteVehicleDialog extends StatelessWidget {
  const Pp10DeleteVehicleDialog({
    required this.vehicle,
    super.key,
    this.onConfirm,
  });

  final Vehicle vehicle;
  final VoidCallback? onConfirm;

  static Future<bool?> show(BuildContext context, Vehicle vehicle) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => Pp10DeleteVehicleDialog(
        vehicle: vehicle,
        onConfirm: () => Navigator.of(ctx).pop(true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Dialog(
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheet,
      ),
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE4E6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.directions_car_rounded,
                color: Color(0xFFE11D48),
                size: 28,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Text(
              l10n?.pp10Title ?? 'Delete this vehicle?',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),

            Text(
              l10n?.pp10Message(
                    '${vehicle.displayName} · ${vehicle.plate}',
                  ) ??
                  '${vehicle.displayName} · ${vehicle.plate} will be removed'
                      ' from your garage. Vehicles with an open claim'
                      ' cannot be deleted.',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),

            AppButton(
              label: l10n?.pp10Confirm ?? 'Delete vehicle',
              variant: AppButtonVariant.danger,
              onPressed: () {
                if (onConfirm != null) {
                  onConfirm!();
                } else {
                  Navigator.of(context).pop(true);
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),

            AppButton(
              label: l10n?.pp10Cancel ?? 'Cancel',
              variant: AppButtonVariant.outlined,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
