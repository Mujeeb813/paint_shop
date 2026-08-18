import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../models/service.dart';
import '../../repositories/customer_repository.dart';
import '../../repositories/bill_repository.dart';
import '../../repositories/service_repository.dart';
import 'widgets/bill_card.dart';
import 'widgets/success_bottom_sheet.dart';

class BillPreviewScreen extends StatefulWidget {
  const BillPreviewScreen({
    super.key,
    this.customerName,
    this.phone,
    this.vehicleName,
    this.services = const [],
    this.totalAmount = 0.0,
    this.advanceAmount = 0.0,
  });

  final String? customerName;
  final String? phone;
  final String? vehicleName;
  final List<Service> services;
  final double totalAmount;
  final double advanceAmount;

  @override
  State<BillPreviewScreen> createState() => _BillPreviewScreenState();
}

class _BillPreviewScreenState extends State<BillPreviewScreen> {
  late String? _customerName;
  late String? _phone;
  late String? _vehicleName;
  late List<Service> _services;
  late double _advanceAmount;
  bool _isEditing = false;
  bool _isSaving = false;

  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  void initState() {
    super.initState();
    _customerName = widget.customerName;
    _phone = widget.phone;
    _vehicleName = widget.vehicleName;
    _services = List<Service>.from(widget.services);
    _advanceAmount = widget.advanceAmount;
  }

  double get _totalAmount {
    if (_services.isEmpty) return widget.totalAmount;
    return _services.fold(0.0, (sum, s) => sum + s.price);
  }

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _editCustomerDetails() {
    final nameController = TextEditingController(text: _customerName ?? '');
    final phoneController = TextEditingController(text: _phone ?? '');
    final vehicleController = TextEditingController(text: _vehicleName ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Edit Customer Details',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: vehicleController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle / Model',
                  prefixIcon: Icon(Icons.directions_car_outlined),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            onPressed: () {
              setState(() {
                _customerName = nameController.text.trim();
                _phone = phoneController.text.trim();
                _vehicleName = vehicleController.text.trim();
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _addOrEditService({int? index, Service? service}) {
    final descController = TextEditingController(text: service?.description ?? '');
    final priceController = TextEditingController(
      text: service != null ? service.price.toStringAsFixed(0) : '',
    );

    final isNew = service == null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isNew ? 'Add Service' : 'Edit Service',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Service Name / Description',
                hintText: 'e.g. Bumper Paint, Dent Removal',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Price (Rs)',
                prefixText: 'Rs ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            onPressed: () {
              final desc = descController.text.trim();
              final price = double.tryParse(priceController.text.trim()) ?? 0.0;

              if (desc.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a service name')),
                );
                return;
              }

              setState(() {
                if (isNew) {
                  _services.add(
                    Service(
                      id: '',
                      createdAt: DateTime.now(),
                      billId: '',
                      description: desc,
                      price: price,
                    ),
                  );
                } else if (index != null) {
                  _services[index] = Service(
                    id: service.id,
                    createdAt: service.createdAt,
                    billId: service.billId,
                    description: desc,
                    price: price,
                  );
                }
              });
              Navigator.pop(ctx);
            },
            child: Text(isNew ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _editAdvanceAmount() {
    final advanceController = TextEditingController(
      text: _advanceAmount > 0 ? _advanceAmount.toStringAsFixed(0) : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Edit Advance Amount',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: TextField(
          controller: advanceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Advance Paid (Rs)',
            prefixText: 'Rs ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            onPressed: () {
              final parsed = double.tryParse(advanceController.text.trim()) ?? 0.0;
              setState(() {
                _advanceAmount = parsed;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveBill() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      // 1. Find or create customer without creating duplicate rows
      final customer = await CustomerRepository.findOrCreateCustomer(
        name: (_customerName != null && _customerName!.isNotEmpty)
            ? _customerName!
            : 'Walk-in Customer',
        phone: _phone,
        vehicle: _vehicleName,
      );

      final total = _totalAmount;
      final advance = _advanceAmount;
      final status = (total - advance <= 0) ? 'paid' : 'pending';

      // 2. Save Bill with total and advance
      final bill = await BillRepository.createBill(
        customerId: customer.id,
        totalAmount: total,
        advanceAmount: advance,
        status: status,
      );

      // 3. Save all service line items
      for (final service in _services) {
        await ServiceRepository.addService(
          billId: bill.id,
          description: service.description,
          price: service.price,
        );
      }

      if (mounted) {
        setState(() {
          _isSaving = false;
          _isEditing = false; // Turn off editing mode for screenshot
        });

        // Small delay to ensure widget tree reflects clean non-edit UI for screenshot
        await Future.delayed(const Duration(milliseconds: 150));
        if (mounted) {
          _showSuccessBottomSheet();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save bill: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showSuccessBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SuccessBottomSheet(
        customerPhone: _phone,
        screenshotController: _screenshotController,
        totalAmount: _totalAmount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 2,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppColors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Bill Preview',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        centerTitle: false,
        actions: [
          TextButton.icon(
            onPressed: _toggleEditing,
            icon: Icon(
              _isEditing ? Icons.check_circle : Icons.edit,
              color: AppColors.white,
              size: 20,
            ),
            label: Text(
              _isEditing ? 'Done' : 'Edit',
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              if (_isEditing)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Edit mode enabled. Tap sections or items to modify.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 12),

              Expanded(
                child: SingleChildScrollView(
                  child: Screenshot(
                    controller: _screenshotController,
                    child: BillCard(
                      customerName: _customerName,
                      phone: _phone,
                      vehicleName: _vehicleName,
                      services: _services,
                      totalAmount: _totalAmount,
                      advanceAmount: _advanceAmount,
                      isEditable: _isEditing,
                      onEditCustomer: _editCustomerDetails,
                      onEditService: (index, s) => _addOrEditService(index: index, service: s),
                      onDeleteService: (index) {
                        setState(() {
                          _services.removeAt(index);
                        });
                      },
                      onAddService: () => _addOrEditService(),
                      onEditAdvance: _editAdvanceAmount,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveBill,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: _isSaving
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 2.5,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Saving Bill...',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.save_outlined,
                                color: AppColors.white,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Save Bill',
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
      ),
    );
  }
}
