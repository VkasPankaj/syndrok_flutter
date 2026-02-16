import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/error/network_exception.dart';
import 'package:syndrok/core/network/dio_provider.dart';
import 'package:syndrok/data/repositories/chat_send_repository.dart';
import 'package:syndrok/features/auth/presentation/auth_state.dart';
import 'package:syndrok/features/chat/data/chat_feedback.dart';
import 'package:syndrok/features/chat/data/full_thread.dart';
import 'package:syndrok/features/auth/presentation/auth_providers.dart';
import '../../../data/repositories/chat_repository.dart';
import '../data/chat_thread.dart';

/// ─────────────────────────────────────────────
/// Repositories
/// ─────────────────────────────────────────────
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final dio = ref.read(dioProvider);
  return ChatRepository(dio);
});

final chatSendRepositoryProvider = Provider<ChatSendRepository>((ref) {
  final dio = ref.read(dioProvider);
  return ChatSendRepository(dio);
});

/// ─────────────────────────────────────────────
/// Fetch threads list (USER-SCOPED QUERY)
/// ─────────────────────────────────────────────
final threadsProvider =
    FutureProvider.autoDispose<List<ChatThread>>((ref) async {
  // 🔐 Tie provider lifecycle to auth session
  final authStatus = ref.watch(authStatusProvider);

  if (authStatus != AuthStatus.authenticated) {
    // No user → no data
    return [];
  }

  final repo = ref.watch(chatRepositoryProvider);
  return repo.getThreads();
});
/// ─────────────────────────────────────────────
/// Load a single thread (QUERY)
/// ─────────────────────────────────────────────
final threadProvider =
    FutureProvider.family<FullThread, String>((ref, threadId) async {
  final repo = ref.watch(chatRepositoryProvider);
  return repo.getThread(threadId);
});

/// ─────────────────────────────────────────────
/// Delete thread (ACTION)
/// ─────────────────────────────────────────────
final deleteThreadProvider =
    NotifierProvider<DeleteThreadNotifier, void>(
  DeleteThreadNotifier.new,
);

class DeleteThreadNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> deleteThread(String threadId) async {
    try {
      await ref.read(chatRepositoryProvider).deleteThread(threadId);

      // Refresh thread list after successful deletion
      ref.invalidate(threadsProvider);
    } on UnauthorizedException {
      // 🔴 global auth failure
      ref.read(authStatusProvider.notifier).logout();
      rethrow;
    }
  }
}

/// ─────────────────────────────────────────────
/// Send chat feedback (ACTION)
/// ─────────────────────────────────────────────
final chatFeedbackProvider =
    NotifierProvider<ChatFeedbackNotifier, void>(
  ChatFeedbackNotifier.new,
);

class ChatFeedbackNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<void> sendFeedback(ChatFeedbackRequest req) async {
    try {
      await ref.read(chatRepositoryProvider).sendChatFeedback(req);
    } on UnauthorizedException {
      // 🔴 global auth failure
      ref.read(authStatusProvider.notifier).logout();
      rethrow;
    }
  }
}
