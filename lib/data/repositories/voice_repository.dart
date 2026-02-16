import 'package:dio/dio.dart';
import 'package:syndrok/core/error/error_mapper.dart';

class VoiceRepository {
  VoiceRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> createSession() async {
    try {
      final res = await _dio.post('/voice/session');
      return res.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }
}
