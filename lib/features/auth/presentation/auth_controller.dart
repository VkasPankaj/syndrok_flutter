import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/auth_repository.dart';
import '../data/auth_models.dart';
import 'auth_state.dart';
import 'auth_providers.dart';

class AuthController extends AsyncNotifier<void> {
  late final AuthRepository _repo;

  @override
  Future<void> build() async {
    _repo = AuthRepository();
  }

  Future<bool> login(String email, String password, WidgetRef ref) async {
    state = const AsyncLoading();
    try {
      final result = await _repo.login(
        LoginRequest(email: email, password: password),
      );

      await _repo.saveJWT(result.token);

      ref.read(authStatusProvider.notifier).state = AuthStatus.authenticated;

      state = const AsyncData(null);
      return true;
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> signup(String fullName, String email, String password, WidgetRef ref) async {
    state = const AsyncLoading();
    try {
      final result = await _repo.signup(
        SignupRequest(fullName: fullName, email: email, password: password),
      );
      print("SIGNUP SUCCESS MESSAGE: $result");

state = const AsyncData(null);
return true;
    
    } catch (e, st) {
  if (e is DioException) {
    print("SIGNUP ERROR: ${e.message}");
    print("STATUS CODE: ${e.response?.statusCode}");
    print("BACKEND RESPONSE: ${e.response?.data}");
  }
  print(st);

  state = AsyncError(e, StackTrace.current);
  return false;
}
}

}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(() => AuthController());
