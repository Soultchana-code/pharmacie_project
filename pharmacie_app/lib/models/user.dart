class User {
  final int id;
  final String username;
  final String email;
  final String phone;
  final String address;
  final bool isPharmacy;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.phone,
    required this.address,
    required this.isPharmacy,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      isPharmacy: json['is_pharmacy'] ?? false,
    );
  }
}