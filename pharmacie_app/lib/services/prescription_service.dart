import 'package:http/http.dart' as http;
import 'dart:convert';

const baseUrl = "http://127.0.0.1:8000/api";

class PrescriptionService {
  Future<List<dynamic>> listPrescriptions(String token) async {
    final res = await http.get(
      Uri.parse("$baseUrl/prescriptions/"),
      headers: {"Authorization": "Bearer $token"},
    );
    return jsonDecode(res.body);
  }

  Future<void> submitPrescription(String token, Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse("$baseUrl/prescriptions/"),
      headers: {"Authorization": "Bearer $token", "Content-Type": "application/json"},
      body: jsonEncode(payload),
    );
    if (res.statusCode != 201) throw Exception("Submit prescription failed: ${res.body}");
  }

  Future<void> approvePrescription(String token, int id) async {
    final res = await http.post(
      Uri.parse("$baseUrl/prescriptions/$id/approve/"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (res.statusCode != 200) throw Exception("Approve failed: ${res.body}");
  }

  Future<void> rejectPrescription(String token, int id) async {
    final res = await http.post(
      Uri.parse("$baseUrl/prescriptions/$id/reject/"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (res.statusCode != 200) throw Exception("Reject failed: ${res.body}");
  }
}