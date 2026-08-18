import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

/// PaintShop logo widget displaying the app icon and "PaintShop" text.
///
/// Shown at the top of the HomeScreen. The icon is a paint spray gun
/// rendered inside a green rounded-rectangle container.
class PaintShopLogo extends StatelessWidget {
  const PaintShopLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Green rounded-square icon container
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.format_paint,
            color: AppColors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'PaintShop',
          style: AppTextStyles.logoTitle,
        ),
      ],
    );
  }
}
