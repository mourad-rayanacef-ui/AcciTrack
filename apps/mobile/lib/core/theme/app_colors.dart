import 'package:flutter/material.dart';

abstract final class AppColors {

  static const ink = Color(0xFF0F2A4A);
  static const blue = Color(0xFF1D4ED8);
  static const blueDark = Color(0xFF1E40AF);
  static const blueLight = Color(0xFFEFF6FF);
  static const blueTint = Color(0xFFE8EEFD);

  static const background = Color(0xFFF5F7FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF1F5F9);
  static const border = Color(0xFFE2E8F0);
  static const borderLight = Color(0xFFE9EDF3);
  static const divider = Color(0xFFE2E8F0);

  static const textPrimary = Color(0xFF0F2A4A);
  static const textSecondary = Color(0xFF64748B);
  static const textMuted = Color(0xFF94A3B8);
  static const textOnPrimary = Color(0xFFFFFFFF);

  static const success = Color(0xFF166534);
  static const successBg = Color(0xFFDCFCE7);
  static const successBorder = Color(0xFFBBF7D0);

  static const warning = Color(0xFF92400E);
  static const warningBg = Color(0xFFFEF3C7);
  static const warningBorder = Color(0xFFFDE68A);
  static const warningAccent = Color(0xFFF59E0B);

  static const error = Color(0xFFB91C1C);
  static const errorBg = Color(0xFFFEE2E2);
  static const errorBorder = Color(0xFFFECACA);

  static const info = Color(0xFF1D4ED8);
  static const infoBg = Color(0xFFEFF6FF);
  static const infoBorder = Color(0xFFBFDBFE);

  static const neutral = Color(0xFF475569);
  static const neutralBg = Color(0xFFF1F5F9);
  static const neutralBorder = Color(0xFFCBD5E1);

  static const shimmerBase = Color(0xFFE2E8F0);
  static const shimmerHighlight = Color(0xFFF1F5F9);

  static const primary = blue;
  static const primaryLight = blueLight;
  static const primarySurface = blueLight;
  static const primaryDark = blueDark;
  static const surfaceHover = surfaceVariant;
  static const borderStrong = neutral;
  static const textTertiary = textMuted;
  static const warningSurface = warningBg;
  static const warningLight = warningBorder;
  static const warningDark = warning;
  static const successSurface = successBg;
}
