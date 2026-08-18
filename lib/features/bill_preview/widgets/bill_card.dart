import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../models/service.dart';
import 'customer_info_row.dart';
import 'service_line_item.dart';
import 'summary_row.dart';

class BillCard extends StatelessWidget {
  const BillCard({
    super.key,
    this.customerName,
    this.phone,
    this.vehicleName,
    required this.services,
    required this.totalAmount,
    required this.advanceAmount,
    this.isEditable = false,
    this.onEditCustomer,
    this.onEditService,
    this.onDeleteService,
    this.onAddService,
    this.onEditAdvance,
  });

  final String? customerName;
  final String? phone;
  final String? vehicleName;
  final List<Service> services;
  final double totalAmount;
  final double advanceAmount;
  final bool isEditable;
  final VoidCallback? onEditCustomer;
  final Function(int index, Service service)? onEditService;
  final Function(int index)? onDeleteService;
  final VoidCallback? onAddService;
  final VoidCallback? onEditAdvance;

  @override
  Widget build(BuildContext context) {
    final remainingAmount = (totalAmount - advanceAmount).clamp(0.0, double.infinity);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Customer Information Header ──
          InkWell(
            onTap: isEditable ? onEditCustomer : null,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CUSTOMER DETAILS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: AppColors.textHint,
                        ),
                      ),
                      if (isEditable)
                        const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CustomerInfoRow(
                    icon: Icons.person_outline,
                    label: 'Customer Name',
                    value: (customerName != null && customerName!.isNotEmpty)
                        ? customerName!
                        : 'Walk-in Customer',
                  ),
                  CustomerInfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: (phone != null && phone!.isNotEmpty) ? phone! : 'Not specified',
                  ),
                  CustomerInfoRow(
                    icon: Icons.directions_car_outlined,
                    label: 'Vehicle Name',
                    value: (vehicleName != null && vehicleName!.isNotEmpty)
                        ? vehicleName!
                        : 'Not specified',
                  ),
                ],
              ),
            ),
          ),

          const Divider(
            color: AppColors.divider,
            thickness: 1,
            height: 1,
          ),

          // ── Service List ──
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'SERVICES / ITEMS',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.textHint,
                      ),
                    ),
                    if (isEditable)
                      TextButton.icon(
                        onPressed: onAddService,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          foregroundColor: AppColors.primary,
                        ),
                        icon: const Icon(Icons.add_circle, size: 16),
                        label: const Text(
                          'Add Service',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (services.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Center(
                      child: Text(
                        isEditable ? 'Tap "+ Add Service" to add items' : 'No services added yet.',
                        style: const TextStyle(color: AppColors.textHint, fontSize: 13),
                      ),
                    ),
                  )
                else
                  ...List.generate(services.length, (index) {
                    final service = services[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: ServiceLineItem(
                              number: index + 1,
                              name: service.description,
                              price: 'Rs ${service.price.toStringAsFixed(0)}',
                            ),
                          ),
                          if (isEditable) ...[
                            IconButton(
                              icon: const Icon(Icons.edit, size: 16, color: AppColors.textHint),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () => onEditService?.call(index, service),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () => onDeleteService?.call(index),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),

          const Divider(
            color: AppColors.divider,
            thickness: 1,
            height: 1,
          ),

          // ── Summary ──
          InkWell(
            onTap: isEditable ? onEditAdvance : null,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Column(
                children: [
                  SummaryRow(
                    label: 'Total',
                    value: 'Rs ${totalAmount.toStringAsFixed(0)}',
                    isBold: true,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Advance',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (isEditable)
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(Icons.edit_outlined, size: 14, color: AppColors.primary),
                            ),
                        ],
                      ),
                      Text(
                        'Rs ${advanceAmount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SummaryRow(
                    label: 'Remaining',
                    value: 'Rs ${remainingAmount.toStringAsFixed(0)}',
                    isHighlighted: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
