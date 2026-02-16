// features/auth/data/auth_repository.dart
import 'package:dio/dio.dart';
import 'package:syndrok/core/error/error_mapper.dart';
import 'package:syndrok/features/auth/data/auth_models.dart';

class AuthRepository {
  AuthRepository(this._dio);
  final Dio _dio;

  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: request.toJson(),
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<AuthResponse> loginWithGoogle(String idToken) async {
    try {
      final response = await _dio.post(
        '/auth/google',
        data: {'idToken': idToken},
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<String> signup(SignupRequest request) async {
    try {
      final response = await _dio.post(
        '/auth/signup',
        data: request.toJson(),
      );
      return response.data.toString();
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }
  Future<void> forgotPassword(String email) async {
  try {
    await _dio.post(
      '/auth/forgot-password',
      data: ForgotPasswordRequest(email: email).toJson(),
    );
  } on DioException catch (e) {
    throw ErrorMapper.fromDio(e);
  }
}

Future<void> resetPassword(String token, String newPassword) async {
  try {
    await _dio.post(
      '/auth/reset-password',
      data: ResetPasswordRequest(
        token: token,
        newPassword: newPassword,
      ).toJson(),
    );
  } on DioException catch (e) {
    throw ErrorMapper.fromDio(e);
  }
}


  /// 🔴 IMPORTANT:
  /// Logout is a *command*, not a query.
  /// We do not swallow errors here.
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }
}
