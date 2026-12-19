class UserModel {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String role; // 'cliente' o 'admin'

  const UserModel({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.role,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      role: (json['role'] ?? 'cliente').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
    };
  }
}