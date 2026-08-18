import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// A circular progress illustration — bigger, bolder, with vibrant gradient
/// and glowing head dot, matching the ss2 design reference.
///
/// Uses [CustomPaint] to draw:
///   1. Light segmented dashes for the unfinished portion.
///   2. A thick gradient-filled arc for the completed portion.
///   3. A bright glowing dot at the arc's leading edge.
class CircularProgressIndicatorWidget extends StatelessWidget {
  const CircularProgressIndicatorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Bigger circle — ss2 style (65% of screen width, clamped)
    final size = (screenWidth * 0.65).clamp(200.0, 280.0);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CircularProgressPainter(),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  /// How much of the circle is "filled" (0.0–1.0). ~75% matches ss2.
  static const double progress = 0.75;

  /// Start angle: roughly 8-o'clock position (bottom-left).
  static const double startAngle = math.pi * 0.65;

  /// Full sweep for 100%.
  static const double fullSweep = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // Thicker stroke — ss2 has a bold arc
    final strokeWidth = size.width * 0.10;
    final radius = (size.width / 2) - strokeWidth / 2 - 4;

    _drawSegmentedTrack(canvas, center, radius, strokeWidth);
    _drawGradientArc(canvas, size, center, radius, strokeWidth);
    _drawGlowDot(canvas, center, radius, strokeWidth);
  }

  /// Draws the light dashed segments for the unfilled portion.
  void _drawSegmentedTrack(
    Canvas canvas,
    Offset center,
    double radius,
    double strokeWidth,
  ) {
    final trackPaint = Paint()
      ..color = AppColors.primaryLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.38
      ..strokeCap = StrokeCap.round;

    const totalDashes = 36;
    final sweepPerDash = fullSweep / totalDashes;
    final filledSweep = fullSweep * progress;
    final unfilledStart = startAngle + filledSweep;
    final unfilledSweep = fullSweep - filledSweep;
    final dashCount = (unfilledSweep / sweepPerDash).floor();

    for (var i = 0; i < dashCount; i++) {
      final angle = unfilledStart + i * sweepPerDash;
      final dashLength = sweepPerDash * 0.40;
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(rect, angle, dashLength, false, trackPaint);
    }
  }

  /// Draws the thick green gradient progress arc.
  void _drawGradientArc(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    double strokeWidth,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Gradient: light green → deep green (ss2 style)
    final gradient = SweepGradient(
      startAngle: startAngle,
      endAngle: startAngle + fullSweep * progress,
      colors: const [
        Color(0xFFA8E6BC), // very light green start
        AppColors.primaryGradientStart,
        AppColors.primary,
      ],
      stops: const [0.0, 0.4, 1.0],
      transform: GradientRotation(startAngle),
    );

    final arcPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, fullSweep * progress, false, arcPaint);
  }

  /// Draws a bright glowing dot at the leading edge of the progress arc.
  void _drawGlowDot(Canvas canvas, Offset center, double radius,
      double strokeWidth) {
    final headAngle = startAngle + fullSweep * progress;
    final dotCenter = Offset(
      center.dx + radius * math.cos(headAngle),
      center.dy + radius * math.sin(headAngle),
    );

    // Large outer glow
    final outerGlowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(dotCenter, strokeWidth * 0.9, outerGlowPaint);

    // Medium glow
    final midGlowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(dotCenter, strokeWidth * 0.55, midGlowPaint);

    // Solid inner dot
    final dotPaint = Paint()..color = AppColors.primary;
    canvas.drawCircle(dotCenter, strokeWidth * 0.38, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
