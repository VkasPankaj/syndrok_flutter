import 'package:dio/dio.dart';
import 'package:syndrok/core/error/error_mapper.dart';
import '../../features/chat/data/stream_init_response.dart';

class ChatSendRepository {
  ChatSendRepository(this._dio);
  final Dio _dio;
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
    throw ErrorMapper.fromDio(e);
  }
}

}
