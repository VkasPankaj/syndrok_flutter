// core/network/dio_factory.dart
import 'package:dio/dio.dart';
import '../config/app_config.dart';

class DioFactory {
  static Dio createApiDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 90),
        responseType: ResponseType.json,
      ),
    );
  }

  static Dio createAuthDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        responseType: ResponseType.json,
      ),
    );
  }
}
