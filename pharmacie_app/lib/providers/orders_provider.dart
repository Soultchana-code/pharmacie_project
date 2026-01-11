import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();
  final ApiService _api = ApiService.instance;

  // 🔹 Données
  List<dynamic> orders = [];

  /// 🔄 Charger les commandes depuis OrderService (avec token)
  Future<void> loadOrders(String token) async {
    orders = await _orderService.listOrders(token);
    notifyListeners();
  }

  /// ➕ Créer une commande via OrderService (avec token)
  Future<Map<String, dynamic>> createOrder(String token, Map<String, dynamic> payload) async {
    final order = await _orderService.createOrder(token, payload);
    await loadOrders(token);
    return order;
  }

  /// ✏️ Mettre à jour le statut d’une commande via OrderService (avec token)
  Future<void> updateOrderStatus(String token, int id, String status) async {
    await _orderService.updateOrderStatus(token, id, status);
    await loadOrders(token);
  }

  /// 🔄 Rafraîchir les commandes via ApiService (sans token)
  Future<void> refresh() async {
    orders = await _api.listOrders();
    notifyListeners();
  }

  /// ➕ Passer une commande via ApiService (sans token)
  Future<Order> placeOrder({
    required String pharmacyName,
    required List<OrderItem> items,
    required String address,
  }) async {
    final o = await _api.createOrder(pharmacyName: pharmacyName, items: items, address: address);
    await refresh();
    return o;
  }

  /// ✏️ Mettre à jour le statut via ApiService (sans token)
  Future<void> updateStatus(String orderId, String status) async {
    await _api.updateOrderStatus(orderId, status);
    await refresh();
  }
}
