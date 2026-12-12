import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/notifications/deadline_notification_service.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';

bool _hasPromptedNotificationPermission = false;

void resetNotificationPermissionPromptForTest() {
  _hasPromptedNotificationPermission = false;
}

Future<bool> maybeRequestDeadlineNotificationPermission(
  BuildContext context,
  DeadlineNotificationService service,
) async {
  try {
    if (await service.hasPermission()) return true;
  } catch (_) {
    return false;
  }
  if (_hasPromptedNotificationPermission || !context.mounted) return false;
  _hasPromptedNotificationPermission = true;

  final allow = await NotificationPermissionSheet.show(context);
  if (allow != true) return false;
  try {
    return await service.requestPermission();
  } catch (_) {
    return false;
  }
}

class NotificationPermissionSheet extends StatelessWidget {
  const NotificationPermissionSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NotificationPermissionSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BottomSheetScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n?.notifPermTitle ?? 'Allow deadline reminders',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.notifications_active_outlined,
                  color: AppColors.blue,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n?.notifPermBody ??
                  'AcciTrack uses local notifications to remind you before '
                      'your mandatory accident declaration deadline expires.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                key: const ValueKey('notif_perm_allow_btn'),
                label: l10n?.notifPermAllow ?? 'Enable reminders',
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              key: const ValueKey('notif_perm_later_btn'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n?.notifPermNotNow ?? 'Not now'),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
