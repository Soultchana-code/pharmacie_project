import 'package:http/http.dart' as http;
import 'dart:convert';

const baseUrl = "http://127.0.0.1:8000/api";

class AuthService {
  /// 🔑 Connexion : retourne le token d'accès
  Future<String> login(String username, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/token/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final accessToken = data['access'];
      // ⚡ Ici tu peux stocker le token avec flutter_secure_storage
      return accessToken;
    } else {
      throw Exception("Login failed: ${res.body}");
    }
  }

  /// 📝 Inscription : envoie les données d’un nouvel utilisateur
  Future<void> register(Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse("$baseUrl/users/register/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(payload),
    );

    if (res.statusCode != 201) {
      throw Exception("Register failed: ${res.body}");
    }
  }

  /// 👤 Récupération du profil utilisateur
  Future<Map<String, dynamic>> me(String token) async {
    final res = await http.get(
      Uri.parse("$baseUrl/users/me/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception("Profile fetch failed: ${res.body}");
    }
  }
}