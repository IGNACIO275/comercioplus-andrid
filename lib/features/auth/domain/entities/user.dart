class User {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? role;
  final String? token;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.role,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? json['nombre'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? json['telefono'],
      role: json['role'] ?? json['rol'] ?? 'cliente',
      token: json['token'],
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