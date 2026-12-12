import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/locale_controller.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/security/application/app_lock_providers.dart';
import 'package:mobile/features/settings/application/settings_providers.dart';
import 'package:mobile/features/settings/presentation/widgets/pp09_logout_dialog.dart';

class Dr16SettingsScreen extends ConsumerWidget {
  const Dr16SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final lockState = ref.watch(appLockProvider);
    final uploadOnWifi = ref.watch(uploadOnWifiOnlyProvider);
    final currentLocale = ref.watch(localeControllerProvider);

    final langName = switch (currentLocale.languageCode) {
      'ar' => 'العربية',
      'fr' => 'Français',
      _ => 'English',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x05000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F2B48),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _getInitials(profile.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.phone,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/settings/profile'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          _buildSectionHeader('ACCOUNT'),
          _buildCard(
            children: [
              _buildRow(
                icon: Icons.verified_user_outlined,
                title: 'My subscription',
                trailingText: 'Plus · Active',
                onTap: () => context.push('/settings/subscription'),
              ),
              const Divider(height: 1, indent: 48, color: Color(0xFFF1F5F9)),
              _buildRow(
                icon: Icons.directions_car_outlined,
                title: 'My vehicles',
                trailingText: '2',
                onTap: () => context.push('/settings/vehicles'),
              ),
              const Divider(height: 1, indent: 48, color: Color(0xFFF1F5F9)),
              _buildRow(
                icon: Icons.notifications_none_outlined,
                title: 'Notifications',
                onTap: () => context.push('/notifications'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSectionHeader('PREFERENCES'),
          _buildCard(
            children: [
              _buildRow(
                icon: Icons.language_outlined,
                title: 'Language',
                trailingText: langName,
                onTap: () => _showLanguageModal(context, ref, currentLocale),
              ),
              const Divider(height: 1, indent: 48, color: Color(0xFFF1F5F9)),
              _buildSwitchRow(
                icon: Icons.photo_outlined,
                title: 'Upload on Wi-Fi only',
                value: uploadOnWifi,
                onChanged: (val) {
                  ref.read(uploadOnWifiOnlyProvider.notifier).state = val;
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          _buildSectionHeader('STORAGE SECURITY'),
          _buildCard(
            children: [
              if (!lockState.hasPinSet) ...[
                _buildRow(
                  icon: Icons.lock_outline,
                  title: 'Storage lock & PIN',
                  trailingText: 'Set up PIN',
                  onTap: () => context.push('/lock/setup'),
                ),
              ] else ...[
                _buildSwitchRow(
                  icon: Icons.lock_outline,
                  title: 'Storage lock',
                  value: true,
                  onChanged: (val) async {
                    if (!val) {
                      await ref.read(appLockProvider.notifier).disablePin();
                    }
                  },
                ),
                const Divider(height: 1, indent: 48, color: Color(0xFFF1F5F9)),
                _buildRow(
                  icon: Icons.pin_outlined,
                  title: 'Change PIN',
                  onTap: () => context.push('/lock/setup'),
                ),
                const Divider(height: 1, indent: 48, color: Color(0xFFF1F5F9)),
                _buildRow(
                  icon: Icons.access_time,
                  title: 'Lock after',
                  trailingText: '1 minute',
                  onTap: () {},
                ),
                const Divider(height: 1, indent: 48, color: Color(0xFFF1F5F9)),
                _buildRow(
                  icon: Icons.lock_clock,
                  title: 'Lock storage now',
                  onTap: () {
                    ref.read(appLockProvider.notifier).lock();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Storage locked. '
                          'Accessing My Storage now requires PIN.',
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),

          _buildSectionHeader('LEGAL & ABOUT'),
          _buildCard(
            children: [
              _buildRow(
                icon: Icons.shield_outlined,
                title: 'Privacy & data',
                onTap: () => context.push('/settings/privacy'),
              ),
              const Divider(height: 1, indent: 48, color: Color(0xFFF1F5F9)),
              _buildRow(
                icon: Icons.help_outline,
                title: 'Help & about',
                onTap: () => context.push('/settings/help'),
              ),
              const Divider(height: 1, indent: 48, color: Color(0xFFF1F5F9)),
              _buildRow(
                icon: Icons.logout,
                title: 'Log out',
                titleColor: const Color(0xFFDC2626),
                iconColor: const Color(0xFFDC2626),
                showChevron: false,
                onTap: () async {
                  final confirmed = await Pp09LogoutDialog.show(context);
                  if ((confirmed ?? false) && context.mounted) {
                    await ref.read(sessionProvider.notifier).signOut();
                    if (context.mounted) {
                      context.go('/auth');
                    }
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  static String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF64748B),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? trailingText,
    Color? iconColor,
    Color? titleColor,
    bool showChevron = true,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(
                icon,
                color: iconColor ?? const Color(0xFF2563EB),
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: titleColor ?? AppColors.ink,
                  ),
                ),
              ),
              if (trailingText != null) ...[
                Text(
                  trailingText,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              if (showChevron)
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF94A3B8),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF2563EB),
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.ink,
              ),
            ),
          ),
          Switch(
            value: value,
            activeColor: const Color(0xFF2563EB),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  void _showLanguageModal(
    BuildContext context,
    WidgetRef ref,
    Locale currentLocale,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Choose language / اختر اللغة',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                _LanguageOptionTile(
                  title: 'العربية',
                  subtitle: 'Arabic (Algeria) - RTL',
                  isSelected: currentLocale.languageCode == 'ar',
                  onTap: () {
                    ref
                        .read(localeControllerProvider.notifier)
                        .switchToArabic();
                    Navigator.of(ctx).pop();
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                _LanguageOptionTile(
                  title: 'Français',
                  subtitle: 'French',
                  isSelected: currentLocale.languageCode == 'fr',
                  onTap: () {
                    ref
                        .read(localeControllerProvider.notifier)
                        .switchToFrench();
                    Navigator.of(ctx).pop();
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                _LanguageOptionTile(
                  title: 'English',
                  subtitle: 'English',
                  isSelected: currentLocale.languageCode == 'en',
                  onTap: () {
                    ref
                        .read(localeControllerProvider.notifier)
                        .switchToEnglish();
                    Navigator.of(ctx).pop();
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF1D4ED8)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF1D4ED8),
                size: 22,
              )
            else
              const Icon(
                Icons.radio_button_unchecked,
                color: Color(0xFF94A3B8),
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
