import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import 'feature_item.dart';

/// A row of three feature items separated by subtle vertical dividers.
///
/// Displays the "AI Powered", "Accurate & Reliable", and
/// "Fast & Efficient" features at the bottom of the Creating Bill screen.
class FeatureRow extends StatelessWidget {
  const FeatureRow({super.key});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FeatureItem(
            icon: Icons.auto_awesome,
            title: 'AI Powered',
            subtitle: 'Smart Invoice Generation',
          ),
          _buildDivider(),
          const FeatureItem(
            icon: Icons.check_circle_outline,
            title: 'Accurate & Reliable',
            subtitle: 'Error-free Billing',
          ),
          _buildDivider(),
          const FeatureItem(
            icon: Icons.description_outlined,
            title: 'Fast & Efficient',
            subtitle: 'Saves Time & Effort',
          ),
        ],
      ),
    );
  }

  /// Builds a subtle vertical divider between feature items.
  Widget _buildDivider() {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: AppColors.divider,
    );
  }
}
