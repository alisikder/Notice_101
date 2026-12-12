import 'package:flutter/material.dart';

/// Centralised colour tokens from the assessment palette.
///
/// All widget colours should reference these tokens rather than raw hex
/// values, so light/dark theming stays consistent.
class AppColors {
  AppColors._();

  /// Primary brand colour: cyan/teal #0891B2
  static const Color primary = Color(0xFF0891B2);

  /// Pale cyan surface #E6F6FA
  static const Color paleCyan = Color(0xFFE6F6FA);

  /// Dark text #0F2530
  static const Color darkText = Color(0xFF0F2530);

  /// Error/accent red #E5484D
  static const Color errorRed = Color(0xFFE5484D);

  /// Unread indicator dot colour (same as primary for non-colour cues,
  /// paired with a "New" label and stronger typography).
  static const Color unreadIndicator = primary;

  /// Surface colour for cards in light mode.
  static const Color cardSurface = Color(0xFFFFFFFF);

  /// Surface colour for cards in dark mode.
  static const Color cardSurfaceDark = Color(0xFF1E2A33);

  /// Subtitle/secondary text colour.
  static const Color subtitle = Color(0xFF5B7280);

  /// Divider colour.
  static const Color divider = Color(0xFFD7E3EA);
}
