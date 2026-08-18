import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// A bottom summary card showing the total outstanding amount.
///
/// Displays a green wallet icon, "Total Outstanding Amount" label,
/// a bold green amount, and a green chevron arrow on the right.
class OutstandingSummaryCard extends StatelessWidget {
  const OutstandingSummaryCard({
    super.key,
    required this.amount,
  });

  /// Formatted outstanding amount string (e.g. "₹14,950.00").
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.primaryLighter,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primaryLight,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Wallet icon
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primarySurface,
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),

          // Text column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Outstanding Amount',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  amount,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),

          // Chevron arrow
          const Icon(
            Icons.chevron_right,
            color: AppColors.primary,
            size: 28,
          ),
        ],
      ),
    );
  }
}
