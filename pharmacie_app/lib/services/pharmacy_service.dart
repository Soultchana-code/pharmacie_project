// lib/services/pharmacy_service.dart
import 'package:http/http.dart' as http;
import 'dart:convert';

const baseUrl = "http://127.0.0.1:8000/api";

class PharmacyService {
  Future<List<dynamic>> listPharmacies(String token) async {
    final res = await http.get(Uri.parse("$baseUrl/pharmacies/"), headers: {"Authorization": "Bearer $token"});
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception("Pharmacy list failed: ${res.body}");
  }
}