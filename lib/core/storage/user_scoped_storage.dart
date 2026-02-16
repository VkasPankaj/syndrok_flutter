import 'package:shared_preferences/shared_preferences.dart';
import 'package:syndrok/features/auth/presentation/auth_session.dart';

class UserScopedStorage {
  UserScopedStorage._();

  static Future<String?> _scopedKey(String key) async {
    final userId = await AuthSession.userId();
    if (userId == null) return null;
    return '${key}_$userId';
  }

  static Future<void> setString(String key, String value) async {
    final scoped = await _scopedKey(key);
    if (scoped == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(scoped, value);
  }

  static Future<String?> getString(String key) async {
    final scoped = await _scopedKey(key);
    if (scoped == null) return null;

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(scoped);
  }

  static Future<void> remove(String key) async {
    final scoped = await _scopedKey(key);
    if (scoped == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(scoped);
  }
}
