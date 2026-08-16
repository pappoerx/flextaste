class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.token,
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final String token;

  bool get isAdmin => role == 'admin';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'token': token,
  };

  factory User.fromJson(Map<String, dynamic> json, [String? token]) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      token: token ?? json['token'] as String? ?? '',
    );
  }

  factory User.fromStoredJson(Map<String, dynamic> json) {
    return User.fromJson(json);
  }
}
