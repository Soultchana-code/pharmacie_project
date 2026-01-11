class OrderItem {
  final int medicineId;
  final String name;
  final int quantity;
  final double unitPrice;

  OrderItem({
    required this.medicineId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      medicineId: json['medicine'],
      name: json['name'],
      quantity: json['quantity'],
      unitPrice: (json['unit_price'] as num).toDouble(),
    );
  }
}

class Order {
  final int id;
  final String pharmacyName;
  final String status;
  final String address;
  final String createdAt;
  final List<OrderItem> items;
  final double total;

  Order({
    required this.id,
    required this.pharmacyName,
    required this.status,
    required this.address,
    required this.createdAt,
    required this.items,
    required this.total,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      pharmacyName: json['pharmacy_name'] ?? '',
      status: json['status'],
      address: json['address'],
      createdAt: json['created_at'],
      items: (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList(),
      total: (json['total'] as num).toDouble(),
    );
  }
}