import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/routing/role_controller.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/shared/domain/user_role.dart';

class Ac01SplashScreen extends ConsumerWidget {
  const Ac01SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final bootstrapAsync = ref.watch(bootstrapProvider);
    final session = ref.watch(sessionProvider);

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: bootstrapAsync.when(
            data: (_) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (session.isAuthenticated) {
                  final role = ref.read(currentRoleProvider);
                  final destination = switch (role) {
                    UserRole.driver => '/home',
                    UserRole.adjuster => '/staff/queue',
                    UserRole.towDriver => '/tow-op/jobs',
                    UserRole.admin => '/admin/stats',
                    UserRole.platformAdmin => '/admin/stats',
                  };
                  context.go(destination);
                } else if (!session.hasCompletedOnboarding) {
                  context.go('/onboarding');
                } else {
                  context.go('/auth');
                }
              });
              return _buildSplashContent(l10n, showLoading: false);
            },
            loading: () => _buildSplashContent(l10n, showLoading: true),
            error: (err, _) => Center(
              child: ErrorView(
                message: l10n.ac01SplashError,
                onRetry: () => ref.invalidate(bootstrapProvider),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSplashContent(
    AppLocalizations l10n, {
    required bool showLoading,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppColors.blue,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.shield_outlined,
            size: 56,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.ac01SplashTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.ac01SplashSubtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
        ),
        const Spacer(),
        if (showLoading) ...[
          const SkeletonLine(width: 140, height: 4),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.ac01SplashLoading,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ],
    );
  }
}
