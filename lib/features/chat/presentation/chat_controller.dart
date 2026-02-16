// lib/features/chat/presentation/chat_controller.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/data/repositories/chat_repository.dart';
import 'package:syndrok/features/chat/data/full_thread.dart';
import 'package:syndrok/features/chat/presentation/chat_providers.dart';
import '../../../data/repositories/chat_send_repository.dart';
import '../data/chat_message.dart';
import '../data/chat_stream_service.dart';
import '../../../core/config/app_config.dart';

class ChatController extends Notifier<List<ChatMessage>> {
  late final ChatSendRepository _sendRepo;
  late final ChatRepository _chatRepo;
  late final ChatStreamService _streamService;

  StreamSubscription<String>? _subscription;
  String threadId = "new";

  @override
  List<ChatMessage> build() {
    _sendRepo = ref.read(chatSendRepositoryProvider);
    _chatRepo = ref.read(chatRepositoryProvider);
    _streamService = ChatStreamService();

    ref.onDispose(() {
      _subscription?.cancel();
      _streamService.close();
    });

    return [];
  }

  Future<void> loadThread(FullThread thread) async {
    threadId = thread.threadId;
    final full = await _chatRepo.getThread(thread.threadId);
    state = [...full.messages];
  }

  Future<void> sendMessage(String text) async {
    state = [
      ...state,
      ChatMessage(
        role: "user",
        content: text,
        timestamp: DateTime.now(),
      ),
    ];

    final res = await _sendRepo.startStream(
      threadId: threadId,
      message: text,
    );

    threadId = res.threadId;

    _startStream(
      itemId: res.itemId,
      token: res.streamToken,
    );
  }

 void _startStream({
  required String itemId,
  required String token,
}) {
  _subscription?.cancel();
  _streamService.close();

  String buffer = "";
  bool assistantMessageCreated = false;

  final url =
      "${AppConfig.baseUrl}/chat/$threadId/stream?token=$token&itemId=$itemId";

  _subscription = _streamService.listen(url: url).listen(
    (chunk) {
      if (chunk.trim().isEmpty) return;

      // Ignore done marker
      if (chunk.trim() == "[DONE]") return;
if (buffer.isNotEmpty && chunk.isNotEmpty) {
      final lastChar = buffer[buffer.length - 1];
      final firstChar = chunk[0];

      final lastIsSpace = lastChar.trim().isEmpty;
      final firstIsSpace = firstChar.trim().isEmpty;

      const punct = ".!?,'\";:\n()[]{}-";
      final lastIsPunct = punct.contains(lastChar);
      final firstIsPunct = punct.contains(firstChar);

      if (!lastIsSpace && !firstIsSpace && !lastIsPunct && !firstIsPunct) {
        buffer += " ";
      }
    }
      buffer += chunk;

      final msg = ChatMessage(
        role: "assistant",
        content: buffer,
        timestamp: DateTime.now(),
      );

      if (assistantMessageCreated &&
          state.isNotEmpty &&
          state.last.role == "assistant") {
        state = [...state.sublist(0, state.length - 1), msg];
      } else {
        assistantMessageCreated = true;
        state = [...state, msg];
      }
    },
    onError: (error) {
      final errorMsg = ChatMessage(
        role: "assistant",
        content: "Sorry, I encountered an error. Please try again.",
        timestamp: DateTime.now(),
      );

      if (state.isNotEmpty && state.last.role == "assistant") {
        state = [...state.sublist(0, state.length - 1), errorMsg];
      } else {
        state = [...state, errorMsg];
      }
    },
    onDone: () {
      if (state.isNotEmpty && state.last.role == "assistant") {
        final lastMsg = state.last;

        final cleanedMsg = ChatMessage(
          role: lastMsg.role,
          content: lastMsg.content.trim(),
          timestamp: lastMsg.timestamp,
        );

        state = [...state.sublist(0, state.length - 1), cleanedMsg];
      }
    },
    cancelOnError: true,
  );
}
}

final chatControllerProvider =
    NotifierProvider.autoDispose<ChatController, List<ChatMessage>>(
  ChatController.new,
);