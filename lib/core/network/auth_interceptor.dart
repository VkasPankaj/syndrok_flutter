// core/network/auth_interceptor.dart
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:syndrok/features/auth/presentation/token_refresher.dart';

typedef SessionExpiredCallback = void Function();

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio apiDio,
    required TokenRefresher refresher,
    required SessionExpiredCallback onSessionExpired,
  })  : _apiDio = apiDio,
        _refresher = refresher,
        _onSessionExpired = onSessionExpired;

  final Dio _apiDio;
  final TokenRefresher _refresher;
  final SessionExpiredCallback _onSessionExpired;

  Future<String>? _refreshing; // 🔐 single-flight refresh

  bool _isAuthEndpoint(RequestOptions options) {
    return options.path.contains('/auth/');
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    if (_isAuthEndpoint(err.requestOptions)) {
      _onSessionExpired();
      return handler.reject(err);
    }

    if (err.requestOptions.extra['retried'] == true) {
      _onSessionExpired();
      return handler.reject(err);
    }

    try {
      _refreshing ??= _refresher.refresh();
      final newToken = await _refreshing;
      _refreshing = null;

      final response = await _apiDio.fetch(
        err.requestOptions.copyWith(
          headers: {
            ...err.requestOptions.headers..remove('Authorization'),
            'Authorization': 'Bearer $newToken',
          },
          extra: {
            ...err.requestOptions.extra,
            'retried': true,
          },
        ),
      );

      handler.resolve(response);
    } catch (_) {
      _refreshing = null;
      _onSessionExpired();
      handler.reject(err);
    }
  }
}
