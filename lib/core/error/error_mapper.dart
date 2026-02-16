import 'package:dio/dio.dart';
import 'package:syndrok/core/error/app_exception.dart';
import 'network_exception.dart';

class ErrorMapper {
  static AppException fromDio(DioException e) {
    // Timeout / network
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const ConnectionException();
    }

    // No response (offline)
    if (e.response == null) {
      return const ConnectionException();
    }

    // Status-based
    switch (e.response!.statusCode) {
      case 401:
        return const UnauthorizedException();
      case 500:
      case 502:
      case 503:
        return const ServerException();
      default:
        return const UnknownException();
    }
  }
}
