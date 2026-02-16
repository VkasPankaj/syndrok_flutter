// features/auth/application/auth_bootstrap.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_models.dart';

class AuthBootstrap {
  static Future<bool> tryRestoreSession(Ref ref) async {
    final refreshToken = await TokenStorage.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      final dio = ref.read(dioProvider);

      final res = await dio.post(
        '/auth/refresh',
        data: RefreshRequest(refreshToken: refreshToken).toJson(),
      );

      final auth = AuthResponse.fromJson(res.data);

      await TokenStorage.saveTokens(
        auth.accessToken,
        auth.refreshToken,
      );

      return true;
    } catch (_) {
      await TokenStorage.clearTokens();
      return false;
    }
  }
}
