import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../../features/chat/data/stream_init_response.dart';

class ChatSendRepository {
  final Dio _dio = DioClient.dio;

  Future<StreamInitResponse> startStream({
  required String threadId,
  required String message,
}) async {
  try {
    final response = await _dio.post(
      '/chat/$threadId/stream-init',
      data: {"text": message},
    );

    return StreamInitResponse.fromJson(response.data);

  } on DioException catch (e) {
    print("❌ STREAM-INIT ERROR");
    print("STATUS: ${e.response?.statusCode}");
    print("BODY: ${e.response?.data}");
    rethrow;
  }
}

}
