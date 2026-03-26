import 'package:flutter/material.dart';

abstract class AppColors {
  // Brand
  static const Color primary = Color(0xFFFF6B2B);
  static const Color primaryLight = Color(0xFFFF8C5A);
  static const Color primaryDark = Color(0xFFE55A1E);

  // Light mode
  static const Color backgroundLight = Color(0xFFF7F7F8);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color dividerLight = Color(0xFFE5E7EB);
  static const Color inputFillLight = Color(0xFFF3F4F6);
  static const Color surfaceVariantLight = Color(0xFFF3F4F6);

  // Dark mode
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF1C1C1E);
  static const Color textPrimaryDark = Color(0xFFF5F5F5);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color dividerDark = Color(0xFF2C2C2E);
  static const Color inputFillDark = Color(0xFF2C2C2E);
  static const Color surfaceVariantDark = Color(0xFF2C2C2E);

  // Semantic
  static const Color success = Color(0xFF22C55E);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Legacy aliases (dark-mode-only constants kept for backward compat)
  // These map to the dark palette so existing hardcoded references still work.
  static const Color background = backgroundDark;
  static const Color surface = surfaceDark;
  static const Color surfaceVariant = surfaceVariantDark;
  static const Color textPrimary = textPrimaryDark;
  static const Color textSecondary = textSecondaryDark;
  static const Color textHint = Color(0xFF6B7280);
  static const Color divider = dividerDark;
  static const Color inputFill = inputFillDark;
  static const Color inputBorder = Color(0xFF3A3A3A);
  static const Color inputFocused = primary;
}
