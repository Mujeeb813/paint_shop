import '../app/services/supabase_service.dart';
import '../models/customer.dart';

class CustomerRepository {
  static final _supabase = SupabaseService.client;

  static Future<List<Customer>> fetchCustomers() async {
    final response = await _supabase
        .from('customers')
        .select()
        .order('created_at', ascending: false);
    return (response as List).map((json) => Customer.fromJson(json)).toList();
  }

  static Future<Customer> addCustomer({
    required String name,
    String? phone,
    String? vehicle,
  }) async {
    final response = await _supabase.from('customers').insert({
      'name': name.trim(),
      'phone': phone?.trim(),
      'vehicle': vehicle?.trim(),
    }).select().single();
    
    return Customer.fromJson(response);
  }

  /// Searches for an existing customer by phone number or name to prevent duplicates.
  /// If found, optionally updates vehicle if previously empty, and returns the customer.
  /// If not found, creates and returns a new customer.
  static Future<Customer> findOrCreateCustomer({
    required String name,
    String? phone,
    String? vehicle,
  }) async {
    final cleanPhone = phone?.trim();
    final cleanName = name.trim().isEmpty ? 'Walk-in Customer' : name.trim();
    final cleanVehicle = vehicle?.trim();

    try {
      // 1. First attempt: search by phone if phone is provided
      if (cleanPhone != null && cleanPhone.isNotEmpty) {
        final phoneMatches = await _supabase
            .from('customers')
            .select()
            .eq('phone', cleanPhone)
            .limit(1);

        if (phoneMatches.isNotEmpty) {
          final existing = Customer.fromJson(phoneMatches.first);
          // If customer has no vehicle recorded, but now we have one, update it
          if ((existing.vehicle == null || existing.vehicle!.isEmpty) &&
              cleanVehicle != null &&
              cleanVehicle.isNotEmpty) {
            await updateCustomer(id: existing.id, vehicle: cleanVehicle);
            return Customer(
              id: existing.id,
              createdAt: existing.createdAt,
              name: existing.name,
              phone: existing.phone,
              vehicle: cleanVehicle,
            );
          }
          return existing;
        }
      }

      // 2. Second attempt: search by name (if name is meaningful)
      if (cleanName.toLowerCase() != 'walk-in customer' && cleanName.isNotEmpty) {
        final nameMatches = await _supabase
            .from('customers')
            .select()
            .ilike('name', cleanName)
            .limit(1);

        if (nameMatches.isNotEmpty) {
          final existing = Customer.fromJson(nameMatches.first);
          return existing;
        }
      }
    } catch (_) {
      // If search fails due to network/query, fallback to addCustomer
    }

    // 3. Not found: create new
    return addCustomer(
      name: cleanName,
      phone: cleanPhone,
      vehicle: cleanVehicle,
    );
  }

  static Future<Customer> updateCustomer({
    required String id,
    String? name,
    String? phone,
    String? vehicle,
  }) async {
    final Map<String, dynamic> updateData = {};
    if (name != null) updateData['name'] = name.trim();
    if (phone != null) updateData['phone'] = phone.trim();
    if (vehicle != null) updateData['vehicle'] = vehicle.trim();

    final response = await _supabase
        .from('customers')
        .update(updateData)
        .eq('id', id)
        .select()
        .single();

    return Customer.fromJson(response);
  }
}
