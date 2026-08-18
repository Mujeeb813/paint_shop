import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// Whether an invoice has been paid or is still pending.
enum PaymentStatus { paid, pending }

/// A single invoice card in the Bill History list.
///
/// Displays:
/// - A colored left border (green = paid, orange = pending)
/// - A document icon in a tinted circle
/// - Invoice ID and amount
/// - Customer name and payment status badge
/// - Vehicle details and date
class InvoiceCard extends StatelessWidget {
  const InvoiceCard({
    super.key,
    required this.invoiceId,
    required this.customerName,
    required this.vehicleName,
    required this.amount,
    required this.date,
    required this.status,
    this.onTap,
  });

  final String invoiceId;
  final String customerName;
  final String vehicleName;
  final String amount;
  final String date;
  final PaymentStatus status;
  final VoidCallback? onTap;

  bool get _isPaid => status == PaymentStatus.paid;
  Color get _statusColor => _isPaid ? AppColors.primary : AppColors.warning;
  Color get _iconBackground =>
      _isPaid ? AppColors.primaryLighter : AppColors.warningLight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 1),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Left colored border accent ──
              Container(
                width: 4,
                color: _statusColor,
              ),

              // ── Card content ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 16, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Document icon circle ──
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _iconBackground,
                        ),
                        child: Icon(
                          Icons.receipt_long_outlined,
                          color: _statusColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // ── Info columns ──
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Row 1: Invoice ID + Amount
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  invoiceId,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  amount,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),

                            // Row 2: Customer + Status badge
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person_outline,
                                      size: 16,
                                      color: AppColors.textHint,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      customerName,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                _buildStatusBadge(),
                              ],
                            ),
                            const SizedBox(height: 4),

                            // Row 3: Vehicle + Date
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.directions_car_outlined,
                                        size: 16,
                                        color: AppColors.textHint,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          vehicleName,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                            color: AppColors.textSecondary,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 14,
                                      color: AppColors.textHint,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      date,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  /// Builds the "Paid" or "Pending" status badge.
  Widget _buildStatusBadge() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          _isPaid ? Icons.check_circle_outline : Icons.access_time,
          size: 15,
          color: _statusColor,
        ),
        const SizedBox(width: 3),
        Text(
          _isPaid ? 'Paid' : 'Pending',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _statusColor,
          ),
        ),
      ],
    );
  }
}
