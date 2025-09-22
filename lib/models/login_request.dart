// lib/models/login_request.dart
import 'dart:convert';

class LoginRequestDTO {
  final String email;
  final String password;

  LoginRequestDTO({required this.email, required this.password});

  String toJson() => jsonEncode({
    'email': email,
    'password': password,
  });
}