import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/token_storage.dart';
import '../../features/auth/data/auth_models.dart';

class AuthRepository {
  final Dio _dio = DioClient.dio;

  Future<AuthResponse> login(LoginRequest request) async {
    final response = await _dio.post(
      '/auth/login',
      data: request.toJson(),
    );
    return AuthResponse.fromJson(response.data);
  }

  Future<String> signup(SignupRequest request) async {
    final response = await _dio.post(
      '/auth/signup',
      data: request.toJson(),
    );
    return response.data.toString();
  }

  Future<void> saveJWT(String token) async {
    await TokenStorage.saveToken(token);
  }

  Future<void> logout() async {
    await TokenStorage.clearToken();
  }
}
