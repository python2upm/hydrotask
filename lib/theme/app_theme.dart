import 'package:flutter/material.dart';

class AppColors {
  // Light tokens
  static const lightBg = Color(0xFFF5F7FB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceAlt = Color(0xFFEEF2F9);
  static const lightPrimary = Color(0xFF0A58F6);
  static const lightText = Color(0xFF0F172A);
  static const lightMuted = Color(0xFF64748B);
  static const lightBorder = Color(0xFFE2E8F0);

  // Dark tokens
  static const darkBg = Color(0xFF0C0F16);
  static const darkSurface = Color(0xFF151A24);
  static const darkSurfaceAlt = Color(0xFF1E2533);
  static const darkPrimary = Color(0xFF3D7BFF);
  static const darkText = Color(0xFFF8FAFC);
  static const darkMuted = Color(0xFF94A3B8);
  static const darkBorder = Color(0xFF262F40);

  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.lightPrimary,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightText,
      ),
      cardColor: AppColors.lightSurface,
      dividerColor: AppColors.lightBorder,
      useMaterial3: true,
    );
  }

  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkPrimary,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkText,
      ),
      cardColor: AppColors.darkSurface,
      dividerColor: AppColors.darkBorder,
      useMaterial3: true,
    );
  }
}
