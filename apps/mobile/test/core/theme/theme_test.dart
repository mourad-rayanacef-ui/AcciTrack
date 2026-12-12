import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/app_typography.dart';

void main() {
  group('Theme tokens', () {
    test('AppColors contains primary ink and blue matching spec', () {
      expect(AppColors.ink, const Color(0xFF0F2A4A));
      expect(AppColors.blue, const Color(0xFF1D4ED8));
      expect(AppColors.success, const Color(0xFF166534));
      expect(AppColors.warning, const Color(0xFF92400E));
      expect(AppColors.error, const Color(0xFFB91C1C));
    });

    test('AppSpacing contains standard scale values', () {
      expect(AppSpacing.xs, 4.0);
      expect(AppSpacing.sm, 8.0);
      expect(AppSpacing.md, 12.0);
      expect(AppSpacing.lg, 16.0);
      expect(AppSpacing.xl, 20.0);
      expect(AppSpacing.xxl, 24.0);
    });

    test('AppRadius contains standard radiuses', () {
      expect(AppRadius.card, AppRadius.borderLg);
      expect(AppRadius.button, AppRadius.borderMd);
      expect(AppRadius.badge, AppRadius.borderSm);
    });

    test('AppTypography selects arabic font family for ar locale', () {
      expect(
        AppTypography.fontFamilyFor(const Locale('ar')),
        AppTypography.fontArabic,
      );
      expect(
        AppTypography.fontFamilyFor(const Locale('en')),
        AppTypography.fontSans,
      );
      expect(
        AppTypography.fontFamilyFor(const Locale('fr')),
        AppTypography.fontSans,
      );
    });

    test('AppTheme creates a valid light ThemeData', () {
      final theme = AppTheme.light();
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.colorScheme.primary, AppColors.blue);
      expect(theme.colorScheme.secondary, AppColors.ink);
      expect(theme.useMaterial3, isTrue);
    });
  });
}
