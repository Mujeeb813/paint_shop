import '../app/services/supabase_service.dart';
import '../models/bill.dart';

class BillRepository {
  static final _supabase = SupabaseService.client;

  static Future<List<Bill>> fetchBills() async {
    final response = await _supabase
        .from('bills')
        .select()
        .order('created_at', ascending: false);
    return (response as List).map((json) => Bill.fromJson(json)).toList();
  }

  static Future<List<Map<String, dynamic>>> fetchBillsWithCustomerInfo() async {
    final response = await _supabase
        .from('bills')
        .select('*, customers(name, vehicle)')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<List<Bill>> fetchBillsByCustomer(String customerId) async {
    final response = await _supabase
        .from('bills')
        .select()
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);
    return (response as List).map((json) => Bill.fromJson(json)).toList();
  }

  static Future<Bill> createBill({
    required String customerId,
    double totalAmount = 0.0,
    double advanceAmount = 0.0,
    String status = 'pending',
  }) async {
    final computedStatus = (totalAmount - advanceAmount <= 0) ? 'paid' : status;

    Map<String, dynamic> insertPayload = {
      'customer_id': customerId,
      'total_amount': totalAmount,
      'status': computedStatus,
    };

    if (advanceAmount > 0) {
      insertPayload['advance_amount'] = advanceAmount;
    }

    try {
      final response = await _supabase
          .from('bills')
          .insert(insertPayload)
          .select()
          .single();
      return Bill.fromJson(response);
    } catch (_) {
      // Graceful fallback if database column advance_amount does not exist in schema
      insertPayload.remove('advance_amount');
      final fallbackResponse = await _supabase
          .from('bills')
          .insert(insertPayload)
          .select()
          .single();
      return Bill(
        id: fallbackResponse['id'] as String? ?? '',
        createdAt: fallbackResponse['created_at'] != null 
            ? DateTime.tryParse(fallbackResponse['created_at'] as String) ?? DateTime.now()
            : DateTime.now(),
        customerId: customerId,
        totalAmount: totalAmount,
        advanceAmount: advanceAmount,
        status: computedStatus,
      );
    }
  }

  static Future<Map<String, dynamic>> fetchBillDetails(String billId) async {
    final response = await _supabase
        .from('bills')
        .select('*, customers(*), services(*)')
        .eq('id', billId)
        .single();
    return response;
  }

  static Future<void> updateBillStatus(String billId, String status) async {
    await _supabase
        .from('bills')
        .update({'status': status})
        .eq('id', billId);
  }

  static Future<void> deleteBill(String billId) async {
    // 1. Delete linked services first
    try {
      await _supabase.from('services').delete().eq('bill_id', billId);
    } catch (_) {}

    // 2. Delete the bill
    await _supabase.from('bills').delete().eq('id', billId);
  }

  static Future<Map<String, dynamic>> fetchDashboardStats() async {
    try {
      final response = await _supabase.from('bills').select();
      final bills = List<Map<String, dynamic>>.from(response);

      final now = DateTime.now();
      double todayRevenue = 0.0;
      double totalOutstanding = 0.0;
      int paidCount = 0;
      int pendingCount = 0;

      for (final b in bills) {
        final total = (b['total_amount'] as num?)?.toDouble() ?? 0.0;
        final advance = (b['advance_amount'] as num?)?.toDouble() ?? 0.0;
        final status = b['status'] as String? ?? 'pending';
        final remaining = (total - advance).clamp(0.0, double.infinity);

        final createdStr = b['created_at'] as String?;
        final createdAt = createdStr != null ? DateTime.tryParse(createdStr) : null;

        final isToday = createdAt != null &&
            createdAt.year == now.year &&
            createdAt.month == now.month &&
            createdAt.day == now.day;

        if (isToday) {
          todayRevenue += (status == 'paid' ? total : advance);
        }

        if (status == 'paid' || remaining <= 0) {
          paidCount++;
        } else {
          pendingCount++;
          totalOutstanding += remaining;
        }
      }

      return {
        'todayRevenue': todayRevenue,
        'totalOutstanding': totalOutstanding,
        'totalBills': bills.length,
        'paidCount': paidCount,
        'pendingCount': pendingCount,
      };
    } catch (_) {
      return {
        'todayRevenue': 0.0,
        'totalOutstanding': 0.0,
        'totalBills': 0,
        'paidCount': 0,
        'pendingCount': 0,
      };
    }
  }
}
