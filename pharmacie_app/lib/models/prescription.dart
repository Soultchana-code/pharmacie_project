class Prescription {
  final int id;
  final String note;
  final String status;
  final String createdAt;
  final int userId;

  Prescription({
    required this.id,
    required this.note,
    required this.status,
    required this.createdAt,
    required this.userId,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      id: json['id'],
      note: json['note'] ?? '',
      status: json['status'],
      createdAt: json['created_at'],
      userId: json['user'],
    );
  }
}