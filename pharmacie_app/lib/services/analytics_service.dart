// lib/services/analytics_service.dart
import 'package:http/http.dart' as http;
import 'dart:convert';

const baseUrl = "http://127.0.0.1:8000/api";

class AnalyticsService {
  Future<Map<String, dynamic>> dashboard(String token) async {
    final res = await http.get(Uri.parse("$baseUrl/analytics/dashboard/"), headers: {"Authorization": "Bearer $token"});
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception("Analytics failed: ${res.body}");
  }
}