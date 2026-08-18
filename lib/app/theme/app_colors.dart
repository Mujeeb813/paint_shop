import 'package:flutter/material.dart';

/// Centralized color constants for the PaintShop app.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF16A34A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF4A4A4A);
  static const Color cardBackground = Color(0xFFF9F9F9);
  static const Color cardShadow = Color(0x1A000000);

  /// Light primary tint for concentric rings and subtle backgrounds.
  static const Color primaryLight = Color(0xFFDCFCE7);

  /// Very light primary tint for outer concentric rings.
  static const Color primaryLighter = Color(0xFFF0FDF4);

  /// Light primary surface for small icon backgrounds (e.g. transcript mic).
  static const Color primarySurface = Color(0xFFE8F8EE);

  /// Subtle divider / border color.
  static const Color divider = Color(0xFFE5E7EB);

  /// Hint / light gray text (e.g. subtitles on loading screens).
  static const Color textHint = Color(0xFF9CA3AF);

  /// Gradient start color for progress arcs (lighter green).
  static const Color primaryGradientStart = Color(0xFF86EFAC);

  /// Red / danger color for negative or remaining amounts.
  static const Color danger = Color(0xFFDC2626);

  /// Orange / warning color for pending status.
  static const Color warning = Color(0xFFEA580C);

  /// Light orange tint for pending icon backgrounds.
  static const Color warningLight = Color(0xFFFFF7ED);

  /// Search bar background.
  static const Color searchBackground = Color(0xFFF5F5F5);
}
