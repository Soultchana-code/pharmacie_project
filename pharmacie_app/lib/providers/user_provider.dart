import 'package:flutter/foundation.dart';
import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  final _authService = AuthService();
  User? _user;
  String? _token;

  User? get user => _user;
  bool get isLoggedIn => _token != null;

  void setToken(String token) {
    _token = token;
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    if (_token == null) return;
    final data = await _authService.me(_token!);
    _user = User.fromJson(data);
    notifyListeners();
  }

  Future<void> updateProfile(Map<String, dynamic> payload) async {
    if (_token == null) return;
    // PATCH /api/users/me/
    // tu peux ajouter une méthode update dans AuthService
    // puis recharger le profil
    await _authService.updateMe(_token!, payload);
    await fetchProfile();
  }

  void logout() {
    _token = null;
    _user = null;
    notifyListeners();
  }
}

class AuthService {
  // Existing methods...

  Future<Map<String, dynamic>> me(String token) async {
    // Implement your GET request to /api/users/me/ here
    // Example using http package:
    // final response = await http.get(
    //   Uri.parse('YOUR_API_URL/api/users/me/'),
    //   headers: {
    //     'Authorization': 'Bearer $token',
    //     'Content-Type': 'application/json',
    //   },
    // );
    // if (response.statusCode != 200) {
    //   throw Exception('Failed to fetch profile');
    // }
    // return jsonDecode(response.body) as Map<String, dynamic>;
    throw UnimplementedError('me() has not been implemented.');
  }

  Future<void> updateMe(String token, Map<String, dynamic> payload) async {
    // Implement your PATCH request to /api/users/me/ here
    // Example using http package:
    // final response = await http.patch(
    //   Uri.parse('YOUR_API_URL/api/users/me/'),
    //   headers: {
    //     'Authorization': 'Bearer $token',
    //     'Content-Type': 'application/json',
    //   },
    //   body: jsonEncode(payload),
    // );
    // if (response.statusCode != 200) {
    //   throw Exception('Failed to update profile');
    // }
  }
}