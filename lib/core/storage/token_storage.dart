import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _jwtKey = 'jwt_token';

  // Singleton pattern (optional, but nice)
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static Future<void> saveToken(String token) async {
    await _storage.write(key: _jwtKey, value: token);
  }

  static Future<String?> getToken() async {
    return _storage.read(key: _jwtKey);
  }

  static Future<void> clearToken() async {
    await _storage.delete(key: _jwtKey);
  }
}
