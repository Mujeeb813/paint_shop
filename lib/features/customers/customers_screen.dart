import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../models/customer.dart';
import '../../repositories/customer_repository.dart';
import '../customer_details/customer_details_screen.dart';
import '../voice_bill/voice_bill_screen.dart';
import 'widgets/customer_search_bar.dart';
import 'widgets/customer_card.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Customer> _allCustomers = [];
  List<Customer> _filteredCustomers = [];
  bool _isLoading = true;
  String _currentQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchCustomers();
  }

  Future<void> _fetchCustomers() async {
    try {
      final customers = await CustomerRepository.fetchCustomers();
      if (mounted) {
        setState(() {
          _allCustomers = customers;
          _applyFilter(_currentQuery);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading customers: $e')),
        );
      }
    }
  }

  void _applyFilter(String query) {
    _currentQuery = query;
    if (query.trim().isEmpty) {
      _filteredCustomers = List.from(_allCustomers);
    } else {
      final q = query.trim().toLowerCase();
      _filteredCustomers = _allCustomers
          .where((c) =>
              c.name.toLowerCase().contains(q) ||
              (c.phone != null && c.phone!.contains(q)) ||
              (c.vehicle != null && c.vehicle!.toLowerCase().contains(q)))
          .toList();
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _applyFilter(query);
    });
  }

  void _showAddCustomerDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final vehicleController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.person_add_alt_1, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Add New Customer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Customer Name *',
                  hintText: 'e.g. Ali Khan',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  hintText: 'e.g. 03001234567',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: vehicleController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle / Model',
                  hintText: 'e.g. Honda Civic 2021',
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
            onPressed: () async {
              final name = nameController.text.trim();
              final phone = phoneController.text.trim();
              final vehicle = vehicleController.text.trim();

              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter customer name')),
                );
                return;
              }

              final messenger = ScaffoldMessenger.of(context);
              final nav = Navigator.of(context);

              try {
                final customer = await CustomerRepository.findOrCreateCustomer(
                  name: name,
                  phone: phone.isNotEmpty ? phone : null,
                  vehicle: vehicle.isNotEmpty ? vehicle : null,
                );

                if (mounted) {
                  if (ctx.mounted) Navigator.pop(ctx);
                  await _fetchCustomers();

                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Customer "${customer.name}" added successfully!'),
                      action: SnackBarAction(
                        label: 'New Bill',
                        textColor: Colors.amberAccent,
                        onPressed: () {
                          nav.push(
                            MaterialPageRoute(
                              builder: (_) => VoiceBillScreen(
                                customerName: customer.name,
                                phone: customer.phone,
                                vehicleName: customer.vehicle,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to add customer: $e')),
                  );
                }
              }
            },
            child: const Text('Save Customer'),
          ),
        ],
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
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Customers',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(
                Icons.person_add_alt_1,
                color: AppColors.white,
                size: 26,
              ),
              tooltip: 'Add Customer',
              onPressed: _showAddCustomerDialog,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchCustomers,
              color: AppColors.primary,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                    child: CustomerSearchBar(
                      onChanged: _onSearchChanged,
                    ),
                  ),
                  Expanded(
                    child: _filteredCustomers.isEmpty
                        ? Center(
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Padding(
                                padding: const EdgeInsets.all(40.0),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.person_search_outlined,
                                      size: 54,
                                      color: AppColors.textHint.withValues(alpha: 0.5),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      _allCustomers.isEmpty
                                          ? 'No customers yet.\nTap "+" above to add your first customer.'
                                          : 'No customers matching "$_currentQuery"',
                                      style: const TextStyle(
                                        color: AppColors.textHint,
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                            itemCount: _filteredCustomers.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final customer = _filteredCustomers[index];
                              return CustomerCard(
                                name: customer.name,
                                phone: (customer.phone != null && customer.phone!.isNotEmpty)
                                    ? customer.phone!
                                    : 'No phone recorded',
                                billCount: 'View Profile',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CustomerDetailsScreen(
                                        customerId: customer.id,
                                        name: customer.name,
                                        phone: customer.phone ?? 'N/A',
                                        vehicleName: customer.vehicle ?? 'N/A',
                                        totalBills: 'Loading...',
                                        outstandingAmount: '...',
                                      ),
                                    ),
                                  ).then((_) => _fetchCustomers());
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}
