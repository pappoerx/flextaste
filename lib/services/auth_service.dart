import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user.dart';

class AuthService {
  static const _baseUrl = 'http://127.0.0.1:8080';

  static Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw AuthException(body['error'] as String? ?? 'Login failed');
    }

    return User.fromJson(
      body['user'] as Map<String, dynamic>,
      body['token'] as String,
    );
  }

  static Future<User> fetchProfile(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/profile'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw AuthException(body['error'] as String? ?? 'Session expired');
    }

    return User.fromJson(body['user'] as Map<String, dynamic>, token);
  }

  static Future<List<User>> fetchUsers(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/users'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      throw AuthException(body['error'] as String? ?? 'Could not load users');
    }

    final users = List<Map<String, dynamic>>.from(
      body['users'] as List<dynamic>,
    );
    return users.map((userJson) => User.fromJson(userJson, token)).toList();
  }
}

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => 'AuthException: $message';
}
