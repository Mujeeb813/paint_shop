class Customer {
  final String id;
  final DateTime createdAt;
  final String name;
  final String? phone;
  final String? vehicle;

  Customer({
    required this.id,
    required this.createdAt,
    required this.name,
    this.phone,
    this.vehicle,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      createdAt: DateTime.parse(json['created_at']),
      name: json['name'],
      phone: json['phone'],
      vehicle: json['vehicle'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'phone': phone,
      'vehicle': vehicle,
    };
  }
}
