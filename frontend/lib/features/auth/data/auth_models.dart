class AuthUser {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final DateTime createdAt;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'].toString(),
      name: json['name'].toString(),
      email: json['email'].toString(),
      phone: json['phone'].toString(),
      role: json['role'].toString(),
      createdAt: DateTime.parse(json['created_at'].toString()),
    );
  }
}

class AuthSession {
  final String accessToken;
  final AuthUser user;

  const AuthSession({required this.accessToken, required this.user});

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'].toString(),
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
