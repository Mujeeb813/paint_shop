import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

/// A large, prominent action card with an icon and label.
/// Used for the "New Voice Bill" card on the HomeScreen.
class LargeActionCard extends StatefulWidget {
  const LargeActionCard({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  State<LargeActionCard> createState() => _LargeActionCardState();
}

class _LargeActionCardState extends State<LargeActionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Animation ko bohot snappy (fast) rakha hai (100ms) taake lag na kare
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    // Subtle scale down (sirf 2% chhota hoga press hone pe)
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Icon size: max 80px, scales with screen width but not too big
    final iconSize = (screenWidth * 0.20).clamp(56.0, 80.0);
    // Vertical padding: responsive to height so no overflow on small screens
    final verticalPad = (screenHeight * 0.065).clamp(28.0, 60.0);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) => _controller.forward(),
            onTapUp: (_) {
              _controller.reverse();
              widget.onTap?.call();
            },
            onTapCancel: () => _controller.reverse(),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: verticalPad,
                horizontal: 24,
              ),
              decoration: BoxDecoration(
                color: Color.lerp(
                  AppColors.cardBackground,
                  AppColors.primary.withValues(alpha: 0.08),
                  _controller.value,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: lerpDouble(12, 6, _controller.value)!,
                    offset: Offset(0, lerpDouble(2, 1, _controller.value)!),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.icon,
                    size: iconSize,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: screenWidth * 0.03),
                  Text(
                    widget.label,
                    style: AppTextStyles.largeCardLabel,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Helper function for interpolation
  double? lerpDouble(num a, num b, double t) {
    return a + (b - a) * t;
  }
}