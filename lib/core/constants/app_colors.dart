import 'package:flutter/material.dart';

abstract class AppColors {
  // 메인 컬러 (에너지 오렌지)
  static const Color primary = Color(0xFFFF6B2B);
  static const Color primaryLight = Color(0xFFFF9255);

  // 배경
  static const Color background = Color(0xFF0F0F0F);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceVariant = Color(0xFF2A2A2A);

  // 텍스트
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textHint = Color(0xFF6C6C6C);

  // 시스템
  static const Color error = Color(0xFFFF3B30);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFCC00);

  // 구분선
  static const Color divider = Color(0xFF2A2A2A);

  // 입력 필드
  static const Color inputFill = Color(0xFF1E1E1E);
  static const Color inputBorder = Color(0xFF3A3A3A);
  static const Color inputFocused = Color(0xFFFF6B2B);
}
