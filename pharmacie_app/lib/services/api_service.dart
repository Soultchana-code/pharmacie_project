import 'dart:math';

class Medicine {
  String id;
  String name;
  String category;
  String symptom;
  double price;
  int stock;
  Medicine({
    required this.id,
    required this.name,
    required this.category,
    required this.symptom,
    required this.price,
    required this.stock,
  });
}

class Category {
  String id;
  String name;
  String description;
  Category({required this.id, required this.name, required this.description});
}

class OrderItem {
  final String medicineId;
  final String name;
  final int quantity;
  final double unitPrice;
  OrderItem({required this.medicineId, required this.name, required this.quantity, required this.unitPrice});
}

class Order {
  final String id;
  final String pharmacyName;
  final List<OrderItem> items;
  final String date;
  final String address;
  String status; // En attente, En cours, Livré
  double get total => items.fold(0, (sum, it) => sum + it.unitPrice * it.quantity);
  Order({
    required this.id,
    required this.pharmacyName,
    required this.items,
    required this.date,
    required this.address,
    required this.status,
  });
}

class Prescription {
  final String id;
  final String userEmail;
  final String note;
  String status; // Soumise, Validée, Rejetée
  Prescription({required this.id, required this.userEmail, required this.note, required this.status});
}

class ApiService {
  static final ApiService instance = ApiService._();
  ApiService._();

  final _rand = Random();
  final List<Category> _categories = [];
  final List<Medicine> _medicines = [];
  final List<Order> _orders = [];
  final List<Prescription> _prescriptions = [];

  // Bootstrap demo data
  void seed() {
    if (_categories.isNotEmpty) return;
    _categories.addAll([
      Category(id: 'cat1', name: 'Antibiotiques', description: 'Contre infections bactériennes'),
      Category(id: 'cat2', name: 'Antidouleur', description: 'Soulagement de la douleur'),
      Category(id: 'cat3', name: 'Vitamines', description: 'Suppléments vitaminiques'),
    ]);
    _medicines.addAll([
      Medicine(id: 'm1', name: 'Paracétamol 500mg', category: 'Antidouleur', symptom: 'Fièvre, Douleur', price: 3.50, stock: 40),
      Medicine(id: 'm2', name: 'Amoxicilline 1g', category: 'Antibiotiques', symptom: 'Infection', price: 8.90, stock: 25),
      Medicine(id: 'm3', name: 'Vitamine C 1000mg', category: 'Vitamines', symptom: 'Fatigue', price: 4.45, stock: 60),
      Medicine(id: 'm4', name: 'Ibuprofène 400mg', category: 'Antidouleur', symptom: 'Inflammation', price: 5.20, stock: 30),
    ]);
  }

  // Categories
  Future<List<Category>> listCategories() async => List.unmodifiable(_categories);
  Future<Category> addCategory(String name, String description) async {
    final c = Category(id: 'cat${_rand.nextInt(1 << 30)}', name: name, description: description);
    _categories.add(c);
    return c;
  }

  // Medicines
  Future<List<Medicine>> listMedicines() async => List.unmodifiable(_medicines);
  Future<Medicine> addMedicine(String name, String category, String symptom, double price, int stock) async {
    final m = Medicine(id: 'm${_rand.nextInt(1 << 30)}', name: name, category: category, symptom: symptom, price: price, stock: stock);
    _medicines.add(m);
    return m;
  }
  Future<void> updateStock(String id, int stock) async {
    final m = _medicines.firstWhere((e) => e.id == id);
    m.stock = stock;
  }
  Future<void> deleteMedicine(String id) async {
    _medicines.removeWhere((e) => e.id == id);
  }

  // Search by name/category/symptom
  Future<List<Medicine>> searchMedicines({String? q, String? category, String? symptom}) async {
    return _medicines.where((m) {
      final matchQ = q == null || q.isEmpty || m.name.toLowerCase().contains(q.toLowerCase());
      final matchCat = category == null || category.isEmpty || m.category == category;
      final matchSym = symptom == null || symptom.isEmpty || m.symptom.toLowerCase().contains(symptom.toLowerCase());
      return matchQ && matchCat && matchSym;
    }).toList();
  }

  // Orders
  Future<Order> createOrder({
    required String pharmacyName,
    required List<OrderItem> items,
    required String address,
  }) async {
    final id = 'ORD-${DateTime.now().millisecondsSinceEpoch}';
    final order = Order(
      id: id,
      pharmacyName: pharmacyName,
      items: items,
      date: _formatDate(DateTime.now()),
      address: address,
      status: 'En attente',
    );
    _orders.add(order);
    return order;
  }

  Future<List<Order>> listOrders() async => List.unmodifiable(_orders);

  Future<void> updateOrderStatus(String orderId, String status) async {
    final o = _orders.firstWhere((e) => e.id == orderId);
    o.status = status;
  }

  // Prescriptions
  Future<Prescription> submitPrescription(String userEmail, String note) async {
    final p = Prescription(id: 'P${_rand.nextInt(1 << 30)}', userEmail: userEmail, note: note, status: 'Soumise');
    _prescriptions.add(p);
    return p;
  }

  Future<List<Prescription>> listPrescriptions() async => List.unmodifiable(_prescriptions);
  Future<void> validatePrescription(String id, bool approve) async {
    final p = _prescriptions.firstWhere((e) => e.id == id);
    p.status = approve ? 'Validée' : 'Rejetée';
  }

  // Pharmacies
  Future<List<Map<String, dynamic>>> listPharmacies(String token) async {
    return [
      {'id': '1', 'name': 'Pharmacie Centrale', 'username': 'centrale@pharma.com', 'address': '10 Boulevard Pharmacie, 75005 Paris'},
      {'id': '2', 'name': 'Pharmacie du Nord', 'username': 'nord@pharma.com', 'address': '5 Rue du Nord, 75018 Paris'},
    ];
  }

  String _formatDate(DateTime dt) {
    // e.g., 01 Dec 2025, 15:29
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final m = months[dt.month - 1];
    return '${dt.day.toString().padLeft(2, '0')} $m ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    // Replace with intl DateFormat when localizing fully.
  }
}
