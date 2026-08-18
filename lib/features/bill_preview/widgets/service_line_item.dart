import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// A single service line item with a green numbered circle,
/// service name, and right-aligned price.
///
/// Used in the service list section of the Bill Preview screen.
class ServiceLineItem extends StatelessWidget {
  const ServiceLineItem({
    super.key,
    required this.number,
    required this.name,
    required this.price,
  });

  /// The 1-based index shown inside the green circle.
  final int number;

  /// Service name (e.g. "Full Body Paint").
  final String name;

  /// Formatted price string (e.g. "₹15,000").
  final String price;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Green numbered circle
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Service name
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Price
          Text(
            price,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
