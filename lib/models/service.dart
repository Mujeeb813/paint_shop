class Service {
  final String id;
  final DateTime createdAt;
  final String billId;
  final String description;
  final double price;

  Service({
    required this.id,
    required this.createdAt,
    required this.billId,
    required this.description,
    required this.price,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      createdAt: DateTime.parse(json['created_at']),
      billId: json['bill_id'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'bill_id': billId,
      'description': description,
      'price': price,
    };
  }
}
