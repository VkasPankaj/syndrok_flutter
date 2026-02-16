import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:syndrok/core/network/dio_provider.dart';
import 'package:syndrok/data/repositories/auth_repository.dart';
import 'package:syndrok/features/onboarding/presentation/onboarding_providers.dart';
import 'package:syndrok/features/profile/presentation/profile_controller.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_models.dart';
import '../application/auth_repository_provider.dart';
import 'auth_providers.dart';

class AuthController extends AsyncNotifier<void> {
  late final AuthRepository _repo;
  late final GoogleSignIn _googleSignIn;

  @override
  Future<void> build() async {
    _repo = ref.read(authRepositoryProvider);

    _googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
      serverClientId:
          '442993514219-c4okucdlm304gverb0hakrdq18gpa31g.apps.googleusercontent.com',
    );
  }

  Future<bool> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final result = await _repo.login(
        LoginRequest(email: email, password: password),
      );

      await TokenStorage.saveTokens(
        result.accessToken,
        result.refreshToken,
      );
      ref.invalidate(dioProvider);
    ref.invalidate(profileProvider);
    ref.invalidate(needsOnboardingProvider);

      // ✅ FIX
      ref.read(authStatusProvider.notifier).setAuthenticated();

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = const AsyncLoading();
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        state = const AsyncData(null);
        return false;
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw Exception('Google ID token missing');
      }

      final result = await _repo.loginWithGoogle(idToken);

      await TokenStorage.saveTokens(
        result.accessToken,
        result.refreshToken,
      );
      ref.invalidate(dioProvider);
    ref.invalidate(profileProvider);
    ref.invalidate(needsOnboardingProvider);
ref.invalidate(needsOnboardingProvider);

      // ✅ FIX
      ref.read(authStatusProvider.notifier).setAuthenticated();

      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }

  Future<bool> signup(String fullName, String email, String password) async {
    state = const AsyncLoading();
    try {
      final result = await _repo.signup(
        SignupRequest(
          fullName: fullName,
          email: email,
          password: password,
        ),
      );

      log("SIGNUP SUCCESS MESSAGE: $result");
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      if (e is DioException) {
        log("SIGNUP ERROR: ${e.message}");
        log("STATUS CODE: ${e.response?.statusCode}");
        log("BACKEND RESPONSE: ${e.response?.data}");
      }
      log(st.toString());
      state = AsyncError(e, st);
      return false;
    }
  }
  Future<bool> forgotPassword(String email) async {
  state = const AsyncLoading();
  try {
    await _repo.forgotPassword(email);
    state = const AsyncData(null);
    return true;
  } catch (e, st) {
    state = AsyncError(e, st);
    return false;
  }
}

Future<bool> resetPassword(String token, String newPassword) async {
  state = const AsyncLoading();
  try {
    await _repo.resetPassword(token, newPassword);
    state = const AsyncData(null);
    return true;
  } catch (e, st) {
    state = AsyncError(e, st);
    return false;
  }
}


  Future<void> logout() async {
    await _repo.logout();
    ref.invalidate(dioProvider);
  ref.invalidate(profileProvider);
  ref.invalidate(needsOnboardingProvider);

    // ✅ FIX
    ref.read(authStatusProvider.notifier).logout();
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);
