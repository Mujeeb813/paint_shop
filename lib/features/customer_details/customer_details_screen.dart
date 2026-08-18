import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/bill.dart';
import '../../repositories/bill_repository.dart';
import '../../repositories/customer_repository.dart';
import 'widgets/profile_card.dart';
import 'widgets/stat_chip.dart';
import 'widgets/bill_history_card.dart';
import '../voice_bill/voice_bill_screen.dart';
import '../history/bill_detail_screen.dart';

class CustomerDetailsScreen extends StatefulWidget {
  const CustomerDetailsScreen({
    super.key,
    required this.customerId,
    required this.name,
    required this.phone,
    required this.vehicleName,
    required this.totalBills,
    required this.outstandingAmount,
  });

  final String customerId;
  final String name;
  final String phone;
  final String vehicleName;
  final String totalBills;
  final String outstandingAmount;

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  late String _currentName;
  late String _currentPhone;
  late String _currentVehicle;

  List<Bill> _bills = [];
  bool _isLoading = true;
  double _totalOutstanding = 0.0;

  @override
  void initState() {
    super.initState();
    _currentName = widget.name;
    _currentPhone = widget.phone;
    _currentVehicle = widget.vehicleName;
    _fetchBills();
  }

  Future<void> _sendWhatsAppPaymentReminder() async {
    final cleanPhone = _currentPhone.replaceAll(RegExp(r'\D'), '');
    var formattedPhone = cleanPhone;
    if (formattedPhone.startsWith('0')) {
      formattedPhone = '92${formattedPhone.substring(1)}';
    } else if (!formattedPhone.startsWith('92') && !formattedPhone.startsWith('+') && formattedPhone.length == 10) {
      formattedPhone = '92$formattedPhone';
    }

    final message = 'Assalam-o-Alaikum $_currentName bhai,\n\nPaintShop par aapka Rs ${_totalOutstanding.toStringAsFixed(0)} baqaya (outstanding balance) hai.\nBaraye meharbani payment clear karwa dein.\n\nShukriya!\nPaintShop AutoCare';
    final text = Uri.encodeComponent(message);

    if (formattedPhone.isEmpty) {
      final url = Uri.parse("https://wa.me/?text=$text");
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } else {
      final url = Uri.parse("https://wa.me/$formattedPhone?text=$text");
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    }
  }

  Future<void> _fetchBills() async {
    try {
      final bills = await BillRepository.fetchBillsByCustomer(widget.customerId);
      
      double outstanding = 0.0;
      for (var bill in bills) {
        if (!bill.isPaid) {
          outstanding += bill.remainingAmount;
        }
      }

      if (mounted) {
        setState(() {
          _bills = bills;
          _totalOutstanding = outstanding;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading bills: $e')),
        );
      }
    }
  }

  void _openBillDetail(Bill bill) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BillDetailScreen(
          billId: bill.id,
          customerName: _currentName,
          phone: _currentPhone == 'N/A' ? null : _currentPhone,
          vehicleName: _currentVehicle == 'N/A' ? null : _currentVehicle,
          totalAmount: bill.totalAmount,
          advanceAmount: bill.advanceAmount,
          status: bill.status,
          date: DateFormat('dd MMM yyyy').format(bill.createdAt),
        ),
      ),
    );

    if (result == true || mounted) {
      _fetchBills();
    }
  }

  void _editCustomer() {
    final nameController = TextEditingController(text: _currentName);
    final phoneController = TextEditingController(text: _currentPhone == 'N/A' ? '' : _currentPhone);
    final vehicleController = TextEditingController(text: _currentVehicle == 'N/A' ? '' : _currentVehicle);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Customer Info', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone_outlined)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: vehicleController,
                decoration: const InputDecoration(labelText: 'Vehicle', prefixIcon: Icon(Icons.directions_car_outlined)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            onPressed: () async {
              final newName = nameController.text.trim();
              final newPhone = phoneController.text.trim();
              final newVehicle = vehicleController.text.trim();

              try {
                await CustomerRepository.updateCustomer(
                  id: widget.customerId,
                  name: newName.isEmpty ? 'Walk-in Customer' : newName,
                  phone: newPhone,
                  vehicle: newVehicle,
                );

                if (mounted) {
                  setState(() {
                    _currentName = newName.isEmpty ? 'Walk-in Customer' : newName;
                    _currentPhone = newPhone.isEmpty ? 'N/A' : newPhone;
                    _currentVehicle = newVehicle.isEmpty ? 'N/A' : newVehicle;
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Customer details updated')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to update: $e')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String memberSince = 'Recent';
    if (_bills.isNotEmpty) {
      final earliest = _bills.last.createdAt;
      memberSince = DateFormat('MMM yyyy').format(earliest);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 2,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Customer Details',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: AppColors.white),
            onPressed: _editCustomer,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchBills,
                color: AppColors.primary,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  children: [
                    ProfileCard(
                      name: _currentName,
                      phone: _currentPhone,
                      vehicle: _currentVehicle,
                    ),
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: StatChip(
                            icon: Icons.receipt_long_outlined,
                            label: 'Total Bills: ${_isLoading ? '...' : _bills.length}',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: StatChip(
                            icon: Icons.account_balance_wallet_outlined,
                            label: 'Due: ${_isLoading ? '...' : 'Rs ${_totalOutstanding.toStringAsFixed(0)}'}',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: StatChip(
                            icon: Icons.calendar_today_outlined,
                            label: 'Since: $memberSince',
                          ),
                        ),
                      ],
                    ),
                    if (!_isLoading && _totalOutstanding > 0) ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: _sendWhatsAppPaymentReminder,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF075E54),
                            side: const BorderSide(color: Color(0xFF25D366), width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.chat, size: 18, color: Color(0xFF25D366)),
                          label: Text(
                            'WhatsApp Reminder (Due: Rs ${_totalOutstanding.toStringAsFixed(0)})',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),

                    const Text(
                      'Bill History',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (_isLoading)
                      const Center(child: Padding(
                        padding: EdgeInsets.all(30.0),
                        child: CircularProgressIndicator(),
                      ))
                    else if (_bills.isEmpty)
                      const Center(child: Padding(
                        padding: EdgeInsets.all(30.0),
                        child: Text('No bills found for this customer.', style: TextStyle(color: AppColors.textHint)),
                      ))
                    else
                      ..._bills.map((bill) {
                        final shortId = bill.id.length >= 5 ? bill.id.substring(0, 5).toUpperCase() : bill.id;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: BillHistoryCard(
                            invoiceNumber: '#INV-$shortId',
                            vehicleName: _currentVehicle,
                            amount: 'Rs ${bill.totalAmount.toStringAsFixed(0)}',
                            date: DateFormat('dd MMM yyyy').format(bill.createdAt),
                            isPaid: bill.isPaid,
                            onTap: () => _openBillDetail(bill),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VoiceBillScreen(
                          customerName: _currentName,
                          vehicleName: _currentVehicle == 'N/A' ? null : _currentVehicle,
                          phone: _currentPhone == 'N/A' ? null : _currentPhone,
                        ),
                      ),
                    ).then((_) => _fetchBills());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.mic,
                        color: AppColors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'New Bill For Customer',
                        style: AppTextStyles.buttonLabel,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
