import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';

class DioClient {
  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 90),
        responseType: ResponseType.json,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Attach JWT if present
          final token = await TokenStorage.getToken();
          print("🔑 ATTACHING TOKEN: $token");
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // JSON headers
          options.headers['Content-Type'] = 'application/json';
          handler.next(options);
        },
        onError: (DioException e, handler) {
          // Later we can handle 401/403 and auto-logout here.
          handler.next(e);
        },
      ),
    );
  }

  static final DioClient _instance = DioClient._internal();

  late final Dio _dio;

  static Dio get dio => _instance._dio;
}
