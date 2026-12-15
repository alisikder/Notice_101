import 'package:flutter/material.dart';

/// Centralised colour tokens from the assessment palette.
///
/// All widget colours should reference these tokens rather than raw hex
/// values, so light/dark theming stays consistent.
class AppColors {
  AppColors._();

  /// Primary brand colour: cyan/teal #0891B2
  static const Color primary = Color(0xFF0891B2);

  /// Primary on dark surfaces for better contrast.
  static const Color primaryDark = Color(0xFF4FB3CC);

  /// Pale cyan surface #E6F6FA (light mode card/surface).
  static const Color paleCyan = Color(0xFFE6F6FA);

  /// Pale cyan used as a subtle light-mode panel tint.
  static const Color paleCyanLight = Color(0xFFF4FBFD);

  /// Dark text — #0F2530 from the assessment palette.
  static const Color darkText = Color(0xFF0F2530);

  /// Dark-mode card surface.
  static const Color cardSurfaceDark = Color(0xFF17252F);

  /// Dark-mode scaffold background.
  static const Color scaffoldDark = Color(0xFF0A151B);

  /// Dark-mode primary text.
  static const Color textDarkMode = Color(0xFFE0E0E0);

  /// Dark-mode secondary/subtitle text (used for read/faded items).
  static const Color subtitleDarkMode = Color(0xFF9FB3C0);

  /// Dark-mode divider.
  static const Color dividerDark = Color(0xFF334755);

  /// Dark-mode surface panel tint (slightly lighter than scaffold).
  static const Color surfacePanelDark = Color(0xFF12202A);

  /// Error/accent red #E5484D
  static const Color errorRed = Color(0xFFE5484D);

  /// Error red softened for dark mode.
  static const Color errorDark = Color(0xFFFF7A80);

  /// Unread indicator dot colour (same as primary for non-colour cues,
  /// paired with a "New" label and stronger typography).
  static const Color unreadIndicator = primary;

  /// Surface colour for cards in light mode.
  static const Color cardSurface = Color(0xFFFFFFFF);

  /// Subtitle/secondary text colour — near black for readability.
  static const Color subtitle = Color(0xFF2B2B2B);

  /// Divider colour.
  static const Color divider = Color(0xFFD7E3EA);
}
