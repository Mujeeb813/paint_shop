import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

/// A small square action card with an icon and label.
///
/// Used for secondary action items on the HomeScreen such as
/// "Bill History", "Customers", and "Settings".
class SmallActionCard extends StatefulWidget {
  const SmallActionCard({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  /// The icon displayed in the center of the card.
  final IconData icon;

  /// The text label shown below the icon.
  final String label;

  /// Optional tap callback for navigation.
  final VoidCallback? onTap;

  @override
  State<SmallActionCard> createState() => _SmallActionCardState();
}

class _SmallActionCardState extends State<SmallActionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Snappy animation duration (100ms) to ensure premium responsive feel
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    // Subtle scale down (3% reduction on press)
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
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
    // Icon size clamp: 32px minimum on very small screens, 44px max
    final iconSize = (screenWidth * 0.095).clamp(32.0, 44.0);
    // Vertical padding: responsive
    final vertPad = (screenWidth * 0.048).clamp(14.0, 22.0);

    return Expanded(
      child: AnimatedBuilder(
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
                padding: EdgeInsets.symmetric(vertical: vertPad, horizontal: 6),
                decoration: BoxDecoration(
                  color: Color.lerp(
                    AppColors.cardBackground,
                    AppColors.primary.withValues(alpha: 0.08),
                    _controller.value,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: lerpDouble(10, 5, _controller.value)!,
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
                    const SizedBox(height: 8),
                    Text(
                      widget.label,
                      style: AppTextStyles.smallCardLabel,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Helper function for interpolation
  double? lerpDouble(num a, num b, double t) {
    return a + (b - a) * t;
  }
}