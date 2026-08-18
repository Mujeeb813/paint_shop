import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Centralized text styles for the PaintShop app.
class AppTextStyles {
  AppTextStyles._();

  /// "PaintShop" logo text style.
  static const TextStyle logoTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
    letterSpacing: 0.5,
  );

  /// "Welcome" heading text style.
  static const TextStyle welcomeHeading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  /// Large card label text style (e.g. "New Voice Bill").
  static const TextStyle largeCardLabel = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// Small card label text style (e.g. "Bill History", "Customers").
  static const TextStyle smallCardLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  /// AppBar title text style.
  static const TextStyle appBarTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// Transcript body text style.
  static const TextStyle transcriptBody = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  /// Primary button label text style.
  static const TextStyle buttonLabel = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );
}
