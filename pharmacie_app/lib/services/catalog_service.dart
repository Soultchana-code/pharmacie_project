import 'package:http/http.dart' as http;
import 'dart:convert';

const baseUrl = "http://127.0.0.1:8000/api";

class CatalogService {
  Future<List<dynamic>> listCategories(String token) async {
    final res = await http.get(
      Uri.parse("$baseUrl/catalog/categories/"),
      headers: {"Authorization": "Bearer $token"},
    );
    return jsonDecode(res.body);
  }

  Future<void> addCategory(String token, Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse("$baseUrl/catalog/categories/"),
      headers: {"Authorization": "Bearer $token", "Content-Type": "application/json"},
      body: jsonEncode(payload),
    );
    if (res.statusCode != 201) throw Exception("Add category failed: ${res.body}");
  }

  Future<List<dynamic>> searchMedicines(String token, {String? q, String? category, String? symptom}) async {
    final uri = Uri.parse("$baseUrl/catalog/medicines/").replace(queryParameters: {
      if (q != null) "q": q,
      if (category != null) "category": category,
      if (symptom != null) "symptom": symptom,
    });
    final res = await http.get(uri, headers: {"Authorization": "Bearer $token"});
    return jsonDecode(res.body);
  }

  Future<void> addMedicine(String token, Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse("$baseUrl/catalog/medicines/"),
      headers: {"Authorization": "Bearer $token", "Content-Type": "application/json"},
      body: jsonEncode(payload),
    );
    if (res.statusCode != 201) throw Exception("Add medicine failed: ${res.body}");
  }

  Future<void> updateMedicine(String token, int id, Map<String, dynamic> payload) async {
    final res = await http.patch(
      Uri.parse("$baseUrl/catalog/medicines/$id/"),
      headers: {"Authorization": "Bearer $token", "Content-Type": "application/json"},
      body: jsonEncode(payload),
    );
    if (res.statusCode != 200) throw Exception("Update medicine failed: ${res.body}");
  }

  Future<void> deleteMedicine(String token, int id) async {
    final res = await http.delete(
      Uri.parse("$baseUrl/catalog/medicines/$id/"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (res.statusCode != 204) throw Exception("Delete medicine failed: ${res.body}");
  }
}