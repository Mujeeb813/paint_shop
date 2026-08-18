import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// Available filters for Bill History.
enum BillFilter {
  all,
  paid,
  pending,
}

/// Filter chips used on the Bill History screen.
///
/// The selected filter is controlled by the parent screen.
class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final BillFilter selectedFilter;
  final ValueChanged<BillFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildChip(
          label: 'All',
          filter: BillFilter.all,
          color: AppColors.primary,
        ),
        const SizedBox(width: 10),
        _buildChip(
          label: 'Paid',
          filter: BillFilter.paid,
          color: AppColors.primary,
        ),
        const SizedBox(width: 10),
        _buildChip(
          label: 'Pending',
          filter: BillFilter.pending,
          color: AppColors.warning,
        ),
      ],
    );
  }

  Widget _buildChip({
    required String label,
    required BillFilter filter,
    required Color color,
  }) {
    final isSelected = selectedFilter == filter;

    return GestureDetector(
      onTap: () => onFilterChanged(filter),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.white : color,
          ),
        ),
      ),
    );
  }
}