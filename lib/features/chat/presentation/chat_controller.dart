import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/data/repositories/chat_repository.dart';
import 'package:syndrok/features/chat/data/full_thread.dart';
import '../../../data/repositories/chat_send_repository.dart';
import '../data/chat_message.dart';
import '../data/chat_stream_service.dart';
import '../../../core/config/app_config.dart';

class ChatController extends Notifier<List<ChatMessage>> {
  final ChatSendRepository _repo = ChatSendRepository();
    late final ChatRepository _repochat =ChatRepository();
  final ChatStreamService _streamService = ChatStreamService();

  String threadId = "new";
  StreamSubscription<String>? _subscription;

  @override
  List<ChatMessage> build() {
    return [];
  }

    /// Load existing thread (fetch full thread with messages)
 Future<void> loadThread(FullThread thread) async {
    threadId = thread.threadId;

    // fetch full thread with messages
    final full = await _repochat.getThread(thread.threadId);

    state = [...full.messages];
  }



  /// User sends a message
  Future<void> sendMessage(String text) async {
    // Add user message instantly
    final userMsg = ChatMessage(
      role: "user",
      content: text,
      timestamp: DateTime.now(),
    );
    state = [...state, userMsg];

    // Call stream-init
    final res =
        await _repo.startStream(threadId: threadId, message: text);

    // If thread was "new", update with new real threadId
    threadId = res.threadId;

    // Start SSE streaming
    _startStream(itemId: res.itemId, token: res.streamToken);
  }

  void _startStream({
  required String itemId,
  required String token,
}) async {
  String currentAssistantText = "";

  // stop old stream
  _subscription?.cancel();
  _streamService.close();

  final url =
      "${AppConfig.baseUrl}/chat/$threadId/stream?token=$token&itemId=$itemId";

  _subscription = _streamService.listen(url: url).listen((chunk) {
    if (chunk == "[DONE]") {
      return;
    }

    currentAssistantText += chunk;

    // Update state (real-time typing)
    if (state.isNotEmpty && state.last.role == "assistant") {
      state = [
        ...state.sublist(0, state.length - 1),
        ChatMessage(
          role: "assistant",
          content: currentAssistantText,
          timestamp: DateTime.now(),
        ),
      ];
    } else {
      state = [
        ...state,
        ChatMessage(
          role: "assistant",
          content: currentAssistantText,
          timestamp: DateTime.now(),
        ),
      ];
    }
  });
}



  void dispose() {
    _subscription?.cancel();
    _streamService.close();
  }
}

final chatControllerProvider =
    NotifierProvider.autoDispose<ChatController, List<ChatMessage>>(
        ChatController.new);
