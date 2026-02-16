import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:syndrok/core/storage/token_storage.dart';
import 'package:syndrok/features/auth/application/auth_bootstrap.dart';
import 'auth_state.dart';

final authStatusProvider =
    NotifierProvider<AuthStatusNotifier, AuthStatus>(
  AuthStatusNotifier.new,
);

class AuthStatusNotifier extends Notifier<AuthStatus> {
  bool _initialized = false;

  @override
  AuthStatus build() {
    if (!_initialized) {
      _initialized = true;
      Future.microtask(_bootstrap);
    }
    return AuthStatus.unknown;
  }

  Future<void> _bootstrap() async {
    try {
      final result = await _restoreSession();

      if (state == AuthStatus.unknown) {
        state = result
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated;
      }
    } catch (_) {
      if (state == AuthStatus.unknown) {
        state = AuthStatus.unauthenticated;
      }
    }
  }

  Future<bool> _restoreSession() async {
    final token = await TokenStorage.getAccessToken();
    if (token == null) return false;

    if (!JwtDecoder.isExpired(token)) {
      return true;
    }

    return AuthBootstrap.tryRestoreSession(ref);
  }

  void setAuthenticated() {
    state = AuthStatus.authenticated;
  }

  void logout() {
    state = AuthStatus.unauthenticated;
  }
}
