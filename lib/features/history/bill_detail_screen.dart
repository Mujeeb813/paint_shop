import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import '../../app/theme/app_colors.dart';
import '../../models/service.dart';
import '../../repositories/service_repository.dart';
import '../../repositories/bill_repository.dart';
import '../bill_preview/widgets/bill_card.dart';

class BillDetailScreen extends StatefulWidget {
  const BillDetailScreen({
    super.key,
    required this.billId,
    required this.customerName,
    this.phone,
    this.vehicleName,
    required this.totalAmount,
    required this.advanceAmount,
    required this.status,
    required this.date,
  });

  final String billId;
  final String customerName;
  final String? phone;
  final String? vehicleName;
  final double totalAmount;
  final double advanceAmount;
  final String status;
  final String date;

  @override
  State<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  List<Service> _services = [];
  bool _isLoadingServices = true;
  late String _currentStatus;
  bool _isUpdatingStatus = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.status;
    _fetchServices();
  }

  Future<void> _fetchServices() async {
    try {
      final services = await ServiceRepository.fetchServices(widget.billId);
      if (mounted) {
        setState(() {
          _services = services;
          _isLoadingServices = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingServices = false);
      }
    }
  }

  Future<void> _togglePaymentStatus() async {
    final newStatus = _currentStatus == 'paid' ? 'pending' : 'paid';
    setState(() => _isUpdatingStatus = true);

    try {
      await BillRepository.updateBillStatus(widget.billId, newStatus);
      if (mounted) {
        setState(() {
          _currentStatus = newStatus;
          _isUpdatingStatus = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bill marked as ${newStatus.toUpperCase()}'),
            backgroundColor: newStatus == 'paid' ? AppColors.primary : AppColors.warning,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      }
    }
  }

  String _cleanPhoneNumber(String? rawPhone) {
    if (rawPhone == null || rawPhone.isEmpty) return '';
    var digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) {
      digits = '92${digits.substring(1)}';
    } else if (!digits.startsWith('92') && !digits.startsWith('+') && digits.length == 10) {
      digits = '92$digits';
    }
    return digits;
  }

  String _generateShareText() {
    final remaining = (widget.totalAmount - widget.advanceAmount).clamp(0.0, double.infinity);
    final invNumber = 'INV-${widget.billId.length >= 5 ? widget.billId.substring(0, 5).toUpperCase() : widget.billId}';

    final buffer = StringBuffer();
    buffer.writeln('🚗 *PaintShop Invoice ($invNumber)*');
    buffer.writeln('📅 Date: ${widget.date}');
    buffer.writeln('👤 Customer: ${widget.customerName}');
    if (widget.vehicleName != null && widget.vehicleName!.isNotEmpty) {
      buffer.writeln('🚘 Vehicle: ${widget.vehicleName}');
    }
    buffer.writeln('\n*Services Performed:*');

    if (_services.isEmpty) {
      buffer.writeln('• General Paint & Body Work: Rs ${widget.totalAmount.toStringAsFixed(0)}');
    } else {
      for (int i = 0; i < _services.length; i++) {
        buffer.writeln('${i + 1}. ${_services[i].description} — Rs ${_services[i].price.toStringAsFixed(0)}');
      }
    }

    buffer.writeln('------------------------------');
    buffer.writeln('💰 *Total: Rs ${widget.totalAmount.toStringAsFixed(0)}*');
    buffer.writeln('💵 Advance Paid: Rs ${widget.advanceAmount.toStringAsFixed(0)}');
    buffer.writeln('⏳ *Remaining Balance: Rs ${remaining.toStringAsFixed(0)}*');
    buffer.writeln('Status: ${_currentStatus.toUpperCase()}');
    buffer.writeln('\nThank you for choosing PaintShop!');

    return buffer.toString();
  }

  Future<void> _shareViaWhatsApp() async {
    final phone = _cleanPhoneNumber(widget.phone);
    final text = Uri.encodeComponent(_generateShareText());

    if (phone.isEmpty) {
      final url = Uri.parse("https://wa.me/?text=$text");
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } else {
      final url = Uri.parse("https://wa.me/$phone?text=$text");
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        final fallbackUrl = Uri.parse("https://api.whatsapp.com/send?phone=$phone&text=$text");
        await launchUrl(fallbackUrl, mode: LaunchMode.externalApplication);
      }
    }
  }

  Future<void> _shareViaSMS() async {
    final phone = widget.phone?.replaceAll(RegExp(r'\D'), '') ?? '';
    final text = _generateShareText();
    final url = Uri.parse("sms:$phone?body=${Uri.encodeComponent(text)}");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open SMS application')),
        );
      }
    }
  }

  Future<void> _downloadOrShareImage() async {
    try {
      final image = await _screenshotController.capture();
      if (image == null) return;

      if (!kIsWeb) {
        final directory = await getApplicationDocumentsDirectory();
        final imagePath = '${directory.path}/invoice_${widget.billId.substring(0, 5)}.png';
        final file = File(imagePath);
        await file.writeAsBytes(image);

        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(imagePath)],
            text: _generateShareText(),
          ),
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invoice captured!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving invoice: $e')),
        );
      }
    }
  }

  Future<void> _confirmDeleteBill() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.delete_forever, color: Colors.redAccent),
            SizedBox(width: 8),
            Text('Delete Invoice?', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete this invoice? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await BillRepository.deleteBill(widget.billId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invoice deleted successfully')),
          );
          Navigator.pop(context, true); // Pop back with refresh
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete invoice: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = _currentStatus == 'paid';
    final invId = 'INV-${widget.billId.length >= 5 ? widget.billId.substring(0, 5).toUpperCase() : widget.billId}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 2,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context, true), // return true so parent refreshes
        ),
        title: Text(
          'Invoice $invId',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.white),
            tooltip: 'Share via WhatsApp',
            onPressed: _shareViaWhatsApp,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            tooltip: 'Delete Invoice',
            onPressed: _confirmDeleteBill,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  children: [
                    // ── Status Banner ──
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isPaid
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : AppColors.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isPaid ? AppColors.primary : AppColors.warning,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isPaid ? Icons.check_circle : Icons.access_time_filled,
                                color: isPaid ? AppColors.primary : AppColors.warning,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isPaid ? 'Payment Received (PAID)' : 'Payment Outstanding (PENDING)',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isPaid ? AppColors.primary : AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: _isUpdatingStatus ? null : _togglePaymentStatus,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              foregroundColor: isPaid ? AppColors.warning : AppColors.primary,
                            ),
                            child: Text(
                              isPaid ? 'Mark Pending' : 'Mark Paid',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Invoice Card in Screenshot ──
                    Screenshot(
                      controller: _screenshotController,
                      child: _isLoadingServices
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.0),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : BillCard(
                              customerName: widget.customerName,
                              phone: widget.phone,
                              vehicleName: widget.vehicleName,
                              services: _services,
                              totalAmount: widget.totalAmount,
                              advanceAmount: widget.advanceAmount,
                              isEditable: false,
                            ),
                    ),

                    const SizedBox(height: 24),

                    // ── Share Options ──
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Share or Export Invoice',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _shareViaWhatsApp,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.chat, size: 20),
                            label: const Text('WhatsApp', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _shareViaSMS,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.sms, size: 20),
                            label: const Text('SMS', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton.filled(
                          onPressed: _downloadOrShareImage,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.all(12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.share, color: Colors.white, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
