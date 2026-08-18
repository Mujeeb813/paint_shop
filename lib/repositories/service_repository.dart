import '../app/services/supabase_service.dart';
import '../models/service.dart';

class ServiceRepository {
  static final _supabase = SupabaseService.client;

  static Future<List<Service>> fetchServices(String billId) async {
    final response = await _supabase
        .from('services')
        .select()
        .eq('bill_id', billId)
        .order('created_at', ascending: true);
    return (response as List).map((json) => Service.fromJson(json)).toList();
  }

  static Future<Service> addService({
    required String billId,
    required String description,
    required double price,
  }) async {
    final response = await _supabase.from('services').insert({
      'bill_id': billId,
      'description': description,
      'price': price,
    }).select().single();
    
    return Service.fromJson(response);
  }
}
