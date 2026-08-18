import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// A large circular microphone button surrounded by soft concentric rings.
///
/// The outermost rings are very light, fading toward the center where
/// a solid green circle contains a white microphone icon.
class MicrophoneButton extends StatelessWidget {
  const MicrophoneButton({
    super.key,
    this.onTap,
    this.isRecording = false,
  });

  /// Optional tap callback (not wired to recording per requirements).
  final VoidCallback? onTap;
  final bool isRecording;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Total diameter of the outermost ring, clamped for all Android sizes.
    final outerSize = (screenWidth * 0.58).clamp(180.0, 260.0);
    // Diameter of the solid green microphone circle.
    final micSize = outerSize * 0.58;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: outerSize,
        height: outerSize,
        child: CustomPaint(
          painter: _ConcentricRingsPainter(),
          child: Center(
            child: Container(
              width: micSize,
              height: micSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 24,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Icon(
                Icons.mic,
                color: AppColors.white,
                size: micSize * 0.45,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints multiple concentric rings with decreasing opacity outward,
/// replicating the soft glow effect in the design.
class _ConcentricRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Ring definitions: (radius fraction, stroke width, opacity)
    const rings = [
      (1.00, 1.2, 0.08),
      (0.90, 1.5, 0.10),
      (0.80, 1.8, 0.13),
      (0.72, 2.5, 0.18),
    ];

    for (final (fraction, strokeWidth, opacity) in rings) {
      final paint = Paint()
        ..color = AppColors.primary.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, maxRadius * fraction, paint);
    }

    // Soft filled glow just outside the mic circle.
    final glowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxRadius * 0.65, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
