import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class CartItem {
  final Medicine medicine;
  int quantity;
  CartItem({required this.medicine, required this.quantity});
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);

  double get total => _items.fold(0, (sum, it) => sum + it.medicine.price * it.quantity);

  void add(Medicine m) {
    final idx = _items.indexWhere((e) => e.medicine.id == m.id);
    if (idx >= 0) {
      _items[idx].quantity += 1;
    } else {
      _items.add(CartItem(medicine: m, quantity: 1));
    }
    notifyListeners();
  }

  void remove(String id) {
    _items.removeWhere((e) => e.medicine.id == id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}