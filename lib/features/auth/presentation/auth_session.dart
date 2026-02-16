import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:syndrok/core/storage/token_storage.dart';

class AuthSession {
  AuthSession._();

  static String? _cachedUserId;

  /// Returns current logged-in userId (from JWT `sub`)
  static Future<String?> userId() async {
    if (_cachedUserId != null) return _cachedUserId;

    final token = await TokenStorage.getAccessToken();
    if (token == null) return null;

    final decoded = JwtDecoder.decode(token);
    final sub = decoded['sub'] as String?;

    _cachedUserId = sub;
    return sub;
  }

  /// Must be called on login / logout
  static void clear() {
    _cachedUserId = null;
  }
}
