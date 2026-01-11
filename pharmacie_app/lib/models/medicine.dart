class Medicine {
  final int id;
  final String name;
  final String categoryName;
  final String symptom;
  final double price;
  final int stock;
  final int owner;

  Medicine({
    required this.id,
    required this.name,
    required this.categoryName,
    required this.symptom,
    required this.price,
    required this.stock,
    required this.owner,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'],
      name: json['name'],
      categoryName: json['category_name'] ?? '',
      symptom: json['symptom'] ?? '',
      price: (json['price'] as num).toDouble(),
      stock: json['stock'],
      owner: json['owner'],
    );
  }
}