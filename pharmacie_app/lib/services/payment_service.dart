// lib/services/payment_service.dart
import 'package:http/http.dart' as http;
import 'dart:convert';

const baseUrl = "http://127.0.0.1:8000/api";

class PaymentService {
  Future<Map<String, dynamic>> initOrangeMoney(String token, {
    required String phoneNumber,
    required double amount,
    required int orderId,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/payments/orange-money/init/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "phone_number": phoneNumber,
        "amount": amount,
        "order_id": orderId,
      }),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return jsonDecode(res.body); // {transaction_id, status, message}
    } else {
      throw Exception("OM init failed: ${res.body}");
    }
  }

  Future<Map<String, dynamic>> checkStatus(String token, String transactionId) async {
    final res = await http.get(
      Uri.parse("$baseUrl/payments/orange-money/status/$transactionId/"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body); // {status: PENDING|SUCCESS|FAILED}
    } else {
      throw Exception("OM status failed: ${res.body}");
    }
  }
}