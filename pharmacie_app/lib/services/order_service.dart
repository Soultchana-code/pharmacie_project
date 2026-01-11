import 'package:http/http.dart' as http;
import 'dart:convert';

const baseUrl = "http://127.0.0.1:8000/api";

class OrderService {
  Future<List<dynamic>> listOrders(String token) async {
    final res = await http.get(
      Uri.parse("$baseUrl/orders/"),
      headers: {"Authorization": "Bearer $token"},
    );
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> createOrder(String token, Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse("$baseUrl/orders/"),
      headers: {"Authorization": "Bearer $token", "Content-Type": "application/json"},
      body: jsonEncode(payload),
    );
    if (res.statusCode == 201) {
      return jsonDecode(res.body);
    } else {
      throw Exception("Create order failed: ${res.body}");
    }
  }

  Future<void> updateOrderStatus(String token, int id, String status) async {
    final res = await http.post(
      Uri.parse("$baseUrl/orders/$id/set_status/"),
      headers: {"Authorization": "Bearer $token", "Content-Type": "application/json"},
      body: jsonEncode({"status": status}),
    );
    if (res.statusCode != 200) throw Exception("Update status failed: ${res.body}");
  }
}