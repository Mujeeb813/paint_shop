class Bill {
  final String id;
  final DateTime createdAt;
  final String customerId;
  final double totalAmount;
  final double advanceAmount;
  final String status;

  Bill({
    required this.id,
    required this.createdAt,
    required this.customerId,
    this.totalAmount = 0.0,
    this.advanceAmount = 0.0,
    this.status = 'pending',
  });

  double get remainingAmount => (totalAmount - advanceAmount).clamp(0.0, double.infinity);
  bool get isPaid => status == 'paid' || remainingAmount <= 0;

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'] as String? ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now() 
          : DateTime.now(),
      customerId: json['customer_id'] as String? ?? '',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      advanceAmount: (json['advance_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'customer_id': customerId,
      'total_amount': totalAmount,
      'status': status,
    };
    if (id.isNotEmpty) map['id'] = id;
    if (advanceAmount > 0) map['advance_amount'] = advanceAmount;
    return map;
  }
}

