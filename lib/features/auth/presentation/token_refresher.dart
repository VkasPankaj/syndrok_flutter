// core/auth/token_refresher.dart
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:syndrok/core/storage/token_storage.dart';
import 'package:syndrok/features/auth/data/auth_models.dart';

class TokenRefresher {
  TokenRefresher(this._authDio);

  final Dio _authDio;

  Completer<String>? _refreshCompleter;
  static const _timeout = Duration(seconds: 10);

  Future<String> refresh() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<String>();

    try {
      final refreshToken = await TokenStorage.getRefreshToken();
      if (refreshToken == null) {
        throw Exception('No refresh token');
      }

      final response = await _authDio
          .post(
            '/auth/refresh',
            data: RefreshRequest(refreshToken: refreshToken).toJson(),
          )
          .timeout(_timeout);

      final auth = AuthResponse.fromJson(response.data);

      await TokenStorage.saveTokens(
        auth.accessToken,
        auth.refreshToken,
      );

      _refreshCompleter!.complete(auth.accessToken);
      return auth.accessToken;
    } catch (e) {
      _refreshCompleter!.completeError(e);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }
}
