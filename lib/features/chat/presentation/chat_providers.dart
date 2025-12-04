import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/features/chat/data/chat_feedback.dart';
import 'package:syndrok/features/chat/data/full_thread.dart';
import '../../../data/repositories/chat_repository.dart';
import '../data/chat_thread.dart';

final chatRepositoryProvider = Provider((ref) => ChatRepository());

/// Fetch threads list
final threadsProvider = FutureProvider<List<ChatThread>>((ref) async {
  final repo = ref.watch(chatRepositoryProvider);
  return repo.getThreads();
});
final chatFeedbackProvider = Provider((ref) {
  return ChatFeedbackController(ref);
});


/// Load a single thread with messages
final threadProvider =
    FutureProvider.family<FullThread, String>((ref, threadId) async {
  final repo = ref.watch(chatRepositoryProvider);
  return repo.getThread(threadId);
});

final deleteThreadProvider =
    Provider((ref) => DeleteThreadController(ref));

class DeleteThreadController {
  final Ref ref;
  DeleteThreadController(this.ref);

  Future<bool> deleteThread(String threadId) async {
    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.deleteThread(threadId);

    // Refresh thread list
    ref.invalidate(threadsProvider);

    return result;
  }

}

class ChatFeedbackController {
  final Ref ref;
  ChatFeedbackController(this.ref);

  Future<bool> sendFeedback(ChatFeedbackRequest req) async {
    return await ref.read(chatRepositoryProvider).sendChatFeedback(req);
  }
}

  