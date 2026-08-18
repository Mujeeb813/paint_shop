import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// A single row in the customer information section.
///
/// Displays a green icon, a label, a colon separator, and a bold value.
/// Used for "Customer Name", "Phone", and "Vehicle Name" rows.
class CustomerInfoRow extends StatelessWidget {
  const CustomerInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  /// Green icon shown at the start of the row.
  final IconData icon;

  /// Field label (e.g. "Customer Name").
  final String label;

  /// Field value (e.g. "Rajesh Kumar").
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 22,
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 115,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Text(
                  ':',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
