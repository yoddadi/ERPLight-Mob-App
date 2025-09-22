// auth_service.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static final FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'auth_token';

  // Save token after successful login
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  // Retrieve token for API calls
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Remove token on logout
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }
}