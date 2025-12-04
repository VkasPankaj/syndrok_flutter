import 'package:dio/dio.dart';
import 'package:syndrok/core/network/dio_client.dart';


class VoiceRepository {
  final Dio _dio = DioClient.dio;

  Future<Map<String, dynamic>> createSession() async {
    final res = await _dio.post("/voice/session");
    return res.data;
  }
}
