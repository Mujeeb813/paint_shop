import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../app/theme/app_colors.dart';
import '../../repositories/bill_repository.dart';
import 'widgets/history_search_bar.dart';
import 'widgets/filter_chips.dart';
import 'widgets/invoice_card.dart';
import 'widgets/outstanding_summary_card.dart';
import 'bill_detail_screen.dart';

class BillHistoryScreen extends StatefulWidget {
  const BillHistoryScreen({super.key});

  @override
  State<BillHistoryScreen> createState() => _BillHistoryScreenState();
}

class _BillHistoryScreenState extends State<BillHistoryScreen> {
  BillFilter _selectedFilter = BillFilter.all;
  String _searchQuery = '';
  
  List<Map<String, dynamic>> _allInvoices = [];
  bool _isLoading = true;
  double _totalOutstanding = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      final invoices = await BillRepository.fetchBillsWithCustomerInfo();
      
      double outstanding = 0.0;
      for (var invoice in invoices) {
        final statusStr = invoice['status'] as String? ?? 'pending';
        final total = (invoice['total_amount'] as num?)?.toDouble() ?? 0.0;
        final advance = (invoice['advance_amount'] as num?)?.toDouble() ?? 0.0;
        final remaining = (total - advance).clamp(0.0, double.infinity);

        if (statusStr != 'paid' && remaining > 0) {
          outstanding += remaining;
        }
      }

      if (mounted) {
        setState(() {
          _allInvoices = invoices;
          _totalOutstanding = outstanding;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading history: $e')),
        );
      }
    }
  }

  void _openBillDetail(Map<String, dynamic> invoiceData) async {
    final customerData = invoiceData['customers'] as Map<String, dynamic>? ?? {};
    final totalAmount = (invoiceData['total_amount'] as num?)?.toDouble() ?? 0.0;
    final advanceAmount = (invoiceData['advance_amount'] as num?)?.toDouble() ?? 0.0;
    final statusStr = invoiceData['status'] as String? ?? 'pending';
    final createdAtStr = invoiceData['created_at'] as String? ?? DateTime.now().toIso8601String();
    final createdAt = DateTime.tryParse(createdAtStr) ?? DateTime.now();

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BillDetailScreen(
          billId: invoiceData['id'] as String,
          customerName: customerData['name'] as String? ?? 'Walk-in Customer',
          phone: customerData['phone'] as String?,
          vehicleName: customerData['vehicle'] as String?,
          totalAmount: totalAmount,
          advanceAmount: advanceAmount,
          status: statusStr,
          date: DateFormat('dd MMM yyyy').format(createdAt),
        ),
      ),
    );

    if (result == true || mounted) {
      _fetchHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredInvoices = _allInvoices.where((invoiceData) {
      final statusStr = invoiceData['status'] as String? ?? 'pending';
      final status = statusStr == 'paid' ? PaymentStatus.paid : PaymentStatus.pending;

      final matchesFilter = switch (_selectedFilter) {
        BillFilter.all => true,
        BillFilter.paid => status == PaymentStatus.paid,
        BillFilter.pending => status == PaymentStatus.pending,
      };

      final query = _searchQuery.trim().toLowerCase();
      
      final customerData = invoiceData['customers'] as Map<String, dynamic>? ?? {};
      final customerName = customerData['name'] as String? ?? 'Unknown';
      final vehicleName = customerData['vehicle'] as String? ?? 'N/A';
      final invoiceId = invoiceData['id'] as String? ?? '';

      final matchesSearch = query.isEmpty ||
          invoiceId.toLowerCase().contains(query) ||
          customerName.toLowerCase().contains(query) ||
          vehicleName.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();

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
          'Bill History',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.white),
            onPressed: () {
              setState(() => _isLoading = true);
              _fetchHistory();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchHistory,
                color: AppColors.primary,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  children: [
                    HistorySearchBar(
                      onSearchChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    FilterChips(
                      selectedFilter: _selectedFilter,
                      onFilterChanged: (filter) {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (filteredInvoices.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Column(
                            children: [
                              Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.textHint.withValues(alpha: 0.5)),
                              const SizedBox(height: 12),
                              const Text(
                                'No invoices match the filter.',
                                style: TextStyle(color: AppColors.textHint, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...filteredInvoices.map((invoiceData) {
                        final customerData = invoiceData['customers'] as Map<String, dynamic>? ?? {};
                        final statusStr = invoiceData['status'] as String? ?? 'pending';
                        final totalAmount = (invoiceData['total_amount'] as num?)?.toDouble() ?? 0.0;
                        final createdAtStr = invoiceData['created_at'] as String? ?? DateTime.now().toIso8601String();
                        final createdAt = DateTime.tryParse(createdAtStr) ?? DateTime.now();
                        final billId = invoiceData['id'] as String? ?? '';
                        final shortId = billId.length >= 5 ? billId.substring(0, 5).toUpperCase() : billId;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: InvoiceCard(
                            invoiceId: 'INV-$shortId',
                            customerName: customerData['name'] as String? ?? 'Walk-in Customer',
                            vehicleName: customerData['vehicle'] as String? ?? 'N/A',
                            amount: 'Rs ${totalAmount.toStringAsFixed(0)}',
                            date: DateFormat('dd MMM yyyy').format(createdAt),
                            status: statusStr == 'paid' ? PaymentStatus.paid : PaymentStatus.pending,
                            onTap: () => _openBillDetail(invoiceData),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: OutstandingSummaryCard(
                amount: _isLoading ? '...' : 'Rs ${_totalOutstanding.toStringAsFixed(0)}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
