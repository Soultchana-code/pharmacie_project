import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';


class AuthServiceProvider extends ChangeNotifier {
  final _authService = AuthService();
  String? _token;
  Map<String, dynamic>? _profile;

  bool get isAuthenticated => _token != null;
  Map<String, dynamic>? get profile => _profile;

  Future<bool> login(String username, String password) async {
    try {
      _token = await _authService.login(username, password);
      await fetchProfile();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> register(Map<String, dynamic> payload) async {
    await _authService.register(payload);
  }

  Future<void> fetchProfile() async {
    if (_token == null) return;
    _profile = await _authService.me(_token!);
    notifyListeners();
  }

  void logout() {
    _token = null;
    _profile = null;
    notifyListeners();
  }

  String? get token => _token;
}

class SimpleAuthProvider extends ChangeNotifier {
  final _authService = AuthService();
  String? _token;

  Future<bool> login(String username, String password) async {
    try {
      _token = await _authService.login(username, password);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> register(Map<String, dynamic> payload) async {
    await _authService.register(payload);
  }

  Future<Map<String, dynamic>> fetchProfile() async {
    if (_token == null) throw Exception("Not logged in");
    return await _authService.me(_token!);
  }
}

class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String address;
  final bool isPharmacy;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.isPharmacy,
  });
}

class AuthProvider extends InMemoryAuthProvider {
}

class InMemoryAuthProvider extends ChangeNotifier {
  UserProfile? _user;

  // In-memory accounts store
  static final Map<String, Map<String, dynamic>> _accounts = {
    'marie@example.com': {
      'password': 'password',
      'name': 'Marie Dubois',
      'phone': '+33612345678',
      'address': '15 Rue de la Santé, 75013 Paris',
      'isPharmacy': false,
    },
    'centrale@pharma.com': {
      'password': 'password',
      'name': 'Pharmacie Centrale',
      'phone': '+33698765432',
      'address': '10 Boulevard Pharmacie, 75005 Paris',
      'isPharmacy': true,
    },
  };

  UserProfile? get user => _user;
  bool get isAuthenticated => _user != null;
  String? get token => _user?.email;

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final acc = _accounts[email];
    if (acc != null && acc['password'] == password) {
      _user = UserProfile(
        name: acc['name'] as String,
        email: email,
        phone: acc['phone'] as String,
        address: acc['address'] as String,
        isPharmacy: acc['isPharmacy'] as bool,
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String address,
    required bool isPharmacy,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (_accounts.containsKey(email)) return false;
    _accounts[email] = {
      'password': password,
      'name': name,
      'phone': phone,
      'address': address,
      'isPharmacy': isPharmacy,
    };
    _user = UserProfile(name: name, email: email, phone: phone, address: address, isPharmacy: isPharmacy);
    notifyListeners();
    return true;
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
