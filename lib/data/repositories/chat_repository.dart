import 'package:dio/dio.dart';
import 'package:syndrok/features/chat/data/chat_feedback.dart';
import 'package:syndrok/features/chat/data/full_thread.dart';
import '../../core/network/dio_client.dart';
import '../../features/chat/data/chat_thread.dart';

class ChatRepository {
  final Dio _dio = DioClient.dio;

  Future<List<ChatThread>> getThreads() async {
    final response = await _dio.get('/chat/threads');
    print("❇️ THREADS RESPONSE: ${response.data}");
    return (response.data as List)
        .map((e) => ChatThread.fromJson(e))
        .toList();
  }

  Future<FullThread> getThread(String threadId) async {
    final response = await _dio.get('/chat/thread/$threadId');
    print(  "❇️ THREAD RESPONSE: ${response.data}");  
    return FullThread.fromJson(response.data);
  }
  Future<bool> deleteThread(String threadId) async {
  try {
    await _dio.delete('/chat/thread/$threadId');
    return true;
  } catch (e) {
    print("DELETE THREAD ERROR: $e");
    return false;
  }
}
Future<bool> sendChatFeedback(ChatFeedbackRequest req) async {
  try {
    await _dio.post('/chat/report', data: req.toJson());
    return true;
  } catch (e) {
    print("CHAT FEEDBACK ERROR: $e");
    return false;
  }
}


}
