import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// The "PaintBill AI" logo header — car + spray gun icon (like ss2).
///
/// Displays a stacked car & paint spray icon above "PaintBill AI" text,
/// followed by a subtitle with thin green divider lines on both sides.
class PaintBillLogo extends StatelessWidget {
  const PaintBillLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Car + Spray gun icon (stacked like ss2) ──
        SizedBox(
          width: 100,
          height: 84,
          child: Stack(
            children: [
              // Car — bottom-left
              Positioned(
                bottom: 0,
                left: 0,
                child: Icon(
                  Icons.directions_car_filled_rounded,
                  color: AppColors.primary,
                  size: 76,
                ),
              ),
              // Spray gun — top-right, rotated
              Positioned(
                top: 0,
                right: 0,
                child: Transform.rotate(
                  angle: -0.55,
                  child: const Icon(
                    Icons.format_paint_rounded,
                    color: AppColors.primary,
                    size: 38,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ── "PaintBill AI" text ──
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'PaintBill ',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.2,
                ),
              ),
              TextSpan(
                text: 'AI',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  color: AppColors.primary,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // ── Subtitle with green lines on both sides ──
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 32, height: 1.5, color: AppColors.primary),
            const SizedBox(width: 10),
            const Text(
              'Car Paint Workshop Billing System',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.textHint,
              ),
            ),
            const SizedBox(width: 10),
            Container(width: 32, height: 1.5, color: AppColors.primary),
          ],
        ),
      ],
    );
  }
}
