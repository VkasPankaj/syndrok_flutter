// core/network/dio_client.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/storage/token_storage.dart';
import 'package:syndrok/features/auth/presentation/session_invalidator.dart';
import 'package:syndrok/features/auth/presentation/token_refresher.dart';
import 'dio_factory.dart';
import 'auth_interceptor.dart';

class DioClient {
  DioClient._internal(this._ref) {
    _authDio = DioFactory.createAuthDio();
    _apiDio = DioFactory.createApiDio();

    final refresher = TokenRefresher(_authDio);
    final invalidator = _ref.read(sessionInvalidatorProvider);

    // 🔐 REQUEST interceptor (ATTACH TOKEN)
    _apiDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!options.path.contains('/auth/')) {
            final token = await TokenStorage.getAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }

          options.headers['Content-Type'] = 'application/json';
          handler.next(options);
        },
onError: (e, handler) {
  print("❌ STATUS: ${e.response?.statusCode}");
  print("❌ DATA: ${e.response?.data}");
  handler.next(e);
}      ),
    );

    // 🔁 AUTH interceptor (REFRESH + RETRY)
    _apiDio.interceptors.add(
      AuthInterceptor(
        apiDio: _apiDio,
        refresher: refresher,
        onSessionExpired: invalidator.invalidate,
      ),
    );
  }

  final Ref _ref;

  late final Dio _apiDio;
  late final Dio _authDio;

  static Dio create(Ref ref) {
    return DioClient._internal(ref)._apiDio;
  }
}
