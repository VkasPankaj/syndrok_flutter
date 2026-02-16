import 'package:dio/dio.dart';
import 'package:syndrok/core/error/error_mapper.dart';
import 'package:syndrok/features/chat/data/chat_feedback.dart';
import 'package:syndrok/features/chat/data/full_thread.dart';
import '../../features/chat/data/chat_thread.dart';

class ChatRepository {
  ChatRepository(this._dio);
  final Dio _dio;

  Future<List<ChatThread>> getThreads() async {
    try {
      final response = await _dio.get('/chat/threads');
      return (response.data as List)
          .map((e) => ChatThread.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<FullThread> getThread(String threadId) async {
    try {
      final response = await _dio.get('/chat/thread/$threadId');
      return FullThread.fromJson(response.data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<void> deleteThread(String threadId) async {
    try {
      await _dio.delete('/chat/thread/$threadId');
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<void> sendChatFeedback(ChatFeedbackRequest req) async {
    try {
      await _dio.post(
        '/chat/report',
        data: req.toJson(),
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }
}
