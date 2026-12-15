import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Light ThemeData using the assessment palette.
final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: const ColorScheme.light(
    primary: AppColors.primary,
    secondary: AppColors.primary,
    error: AppColors.errorRed,
    surface: AppColors.cardSurface,
    onPrimary: Colors.white,
    onSurface: AppColors.darkText,
    onSurfaceVariant: AppColors.subtitle,
  ),
  scaffoldBackgroundColor: AppColors.paleCyanLight,
  cardTheme: const CardThemeData(
    color: AppColors.cardSurface,
    elevation: 1,
    shadowColor: Colors.black12,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      side: const BorderSide(color: AppColors.primary),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
    ),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  ),
  chipTheme: const ChipThemeData(
    backgroundColor: AppColors.paleCyan,
    selectedColor: AppColors.primary,
    labelStyle: TextStyle(color: AppColors.darkText),
    secondaryLabelStyle: TextStyle(color: AppColors.primary),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.bold,
      fontSize: 24,
    ),
    titleLarge: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.w600,
      fontSize: 18,
    ),
    bodyLarge: TextStyle(color: AppColors.darkText, fontSize: 16),
    bodyMedium: TextStyle(color: AppColors.subtitle, fontSize: 14),
    labelLarge: TextStyle(
      color: AppColors.darkText,
      fontWeight: FontWeight.w500,
      fontSize: 14,
    ),
  ),
);

/// Dark ThemeData using the assessment palette.
final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: const ColorScheme.dark(
    primary: AppColors.primaryDark,
    secondary: AppColors.primaryDark,
    error: AppColors.errorDark,
    surface: AppColors.cardSurfaceDark,
    onPrimary: AppColors.darkText,
    onSurface: AppColors.textDarkMode,
    onSurfaceVariant: AppColors.subtitleDarkMode,
  ),
  scaffoldBackgroundColor: AppColors.scaffoldDark,
  cardTheme: const CardThemeData(
    color: AppColors.cardSurfaceDark,
    elevation: 1,
    shadowColor: Colors.black54,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primaryDark,
      side: const BorderSide(color: AppColors.primaryDark),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
    ),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  ),
  chipTheme: const ChipThemeData(
    backgroundColor: AppColors.surfacePanelDark,
    selectedColor: AppColors.primaryDark,
    labelStyle: TextStyle(color: Colors.white),
    secondaryLabelStyle: TextStyle(color: AppColors.primaryDark),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      color: AppColors.textDarkMode,
      fontWeight: FontWeight.bold,
      fontSize: 24,
    ),
    titleLarge: TextStyle(
      color: AppColors.textDarkMode,
      fontWeight: FontWeight.w600,
      fontSize: 18,
    ),
    bodyLarge: TextStyle(color: AppColors.textDarkMode, fontSize: 16),
    bodyMedium: TextStyle(color: AppColors.subtitleDarkMode, fontSize: 14),
    labelLarge: TextStyle(
      color: AppColors.textDarkMode,
      fontWeight: FontWeight.w500,
      fontSize: 14,
    ),
  ),
);
