import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// A static green voice waveform visualisation.
///
/// Uses [CustomPaint] to draw vertical bars of varying heights,
/// replicating the waveform pattern shown in the design.
/// This is purely decorative — no audio data is involved.
class VoiceWaveform extends StatelessWidget {
  const VoiceWaveform({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return SizedBox(
      width: screenWidth * 0.82,
      height: 56,
      child: CustomPaint(
        painter: _WaveformPainter(),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  // Normalised bar heights (0.0–1.0) designed to match the screenshot pattern:
  // small dots on left → medium bars → tall bars right-of-center → fade out.
  static const List<double> _barHeights = [
    // Left dot region
    0.08, 0.08, 0.10, 0.08, 0.10, 0.08, 0.10,
    // Ramp up
    0.18, 0.30, 0.14, 0.35, 0.20, 0.42, 0.28,
    // Medium section
    0.50, 0.30, 0.55, 0.18, 0.60, 0.35, 0.48,
    // Tall section
    0.25, 0.65, 0.40, 0.75, 0.50, 0.85, 0.45,
    // Peak region
    0.70, 0.38, 0.90, 0.55, 1.00, 0.60, 0.80,
    // Ramp down
    0.45, 0.70, 0.35, 0.55, 0.28, 0.40, 0.22,
    // Tail
    0.30, 0.15, 0.22, 0.12, 0.18, 0.10, 0.08,
    // Right dots
    0.08, 0.10, 0.08, 0.08, 0.10, 0.08, 0.08,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final barCount = _barHeights.length;
    final barWidth = 2.4;
    final totalBarsWidth = barCount * barWidth;
    final totalGapsWidth = size.width - totalBarsWidth;
    final gap = totalGapsWidth / (barCount - 1);
    final centerY = size.height / 2;

    final paint = Paint()
      ..color = AppColors.primary
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.fill;

    for (var i = 0; i < barCount; i++) {
      final x = i * (barWidth + gap);
      final barHeight = _barHeights[i] * size.height;
      final top = centerY - barHeight / 2;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, top, barWidth, barHeight),
        const Radius.circular(1.2),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
