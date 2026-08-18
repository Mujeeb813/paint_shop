import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// A single row in the bill summary section (Total, Advance, Remaining).
///
/// Supports an optional [isHighlighted] flag to render both the label
/// and value in red (used for the "Remaining" row).
class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.isHighlighted = false,
    this.isBold = false,
  });

  /// Row label (e.g. "Total", "Advance", "Remaining").
  final String label;

  /// Formatted amount string (e.g. "₹21,000").
  final String value;

  /// If true, renders both label and value in red (danger color).
  final bool isHighlighted;

  /// If true, renders both label and value in bold.
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final color = isHighlighted ? AppColors.danger : AppColors.textPrimary;
    final weight = (isBold || isHighlighted)
        ? FontWeight.w700
        : FontWeight.w400;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: weight,
              color: color,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
