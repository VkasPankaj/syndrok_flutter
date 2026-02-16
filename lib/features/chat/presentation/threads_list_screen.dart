// lib/features/chat/presentation/threads_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:syndrok/core/theme/context_x.dart'; // ← Our theme extension

import 'chat_providers.dart';
import './../data/chat_thread.dart';

class ThreadsListScreen extends ConsumerStatefulWidget {
  const ThreadsListScreen({super.key});

  @override
  ConsumerState createState() => _ThreadsListScreenState();
}

class _ThreadsListScreenState extends ConsumerState<ThreadsListScreen> {
  List<ChatThread> localThreads = [];
  bool initialized = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncData = ref.watch(threadsProvider);

    asyncData.whenData((threads) {
      if (!initialized) {
        localThreads = [...threads];
        initialized = true;
      }
    });

    final filteredThreads = localThreads.where((thread) {
      return thread.threadTitle.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: context.text, size: 20),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/chat');
            }
          },
        ),
        title: Text(
          "Your Chats",
          style: context.title,
        ),
        centerTitle: true,
      ),
      body: asyncData.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: context.primary),
        ),
        error: (err, _) => Center(
          child: Text(
            "Error: $err",
            style: context.body.copyWith(color: context.textSecondary),
          ),
        ),
        data: (_) {
          if (localThreads.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 64,
                    color: context.text.withOpacity(0.2),
                  ),
                  SizedBox(height: context.spaceMd),
                  Text(
                    "No chats yet",
                    style: context.titleMd.copyWith(color: context.muted),
                  ),
                  SizedBox(height: context.spaceSm),
                  Text(
                    "Start a new conversation",
                    style: context.bodySm.copyWith(color: context.text.withOpacity(0.3)),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Search bar
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: context.divider, width: 1),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(context.spaceMd, context.spaceMd, context.spaceMd, context.spaceMd),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.surface,
                    borderRadius: BorderRadius.circular(context.radiusMd),
                    border: Border.all(color: context.text.withOpacity(0.05)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: context.body,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: "Search conversations",
                      hintStyle: context.body.copyWith(color: context.hint),
                      prefixIcon: Icon(Icons.search, color: context.hint, size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: context.spaceMd, vertical: context.spaceMd),
                    ),
                  ),
                ),
              ),

              // Chat list
              Expanded(
                child: filteredThreads.isEmpty
                    ? Center(
                        child: Text(
                          "No chats found",
                          style: context.bodyLg.copyWith(color: context.muted),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: filteredThreads.length,
                        separatorBuilder: (context, index) => Divider(
                          height: 1,
                          thickness: 1,
                          color: context.divider,
                          indent: 76,
                        ),
                        itemBuilder: (context, index) => _buildThreadCard(context, filteredThreads[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildThreadCard(BuildContext context, ChatThread thread) {
    final timeAgo = _getTimeAgo(thread.lastMessageAt);
    final gradient = _getAvatarGradient(thread.threadTitle);

    return Dismissible(
      key: ValueKey(thread.threadId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: context.spaceLg),
        color: context.danger,
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 24),
      ),
      confirmDismiss: (_) => _confirmDelete(context, thread.threadTitle),
      onDismissed: (_) async {
        final index = localThreads.indexOf(thread);
        setState(() => localThreads.remove(thread));
try {
  await ref
      .read(deleteThreadProvider.notifier)
      .deleteThread(thread.threadId);
} catch (_) {
  if (!mounted) return;

  setState(() => localThreads.insert(index, thread));

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: const Text("Delete failed"),
      backgroundColor: context.danger,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radiusSm),
      ),
    ),
  );
}


        ref.invalidate(threadsProvider);
      },
      child: Material(
        color: context.bg,
        child: InkWell(
          onTap: () => context.push('/chat/${thread.threadId}'),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: context.spaceMd, vertical: context.spaceMd),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar with gradient
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradient),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: gradient[0].withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    thread.threadTitle[0].toUpperCase(),
                    style: context.titleMd.copyWith(fontSize: 20),
                  ),
                ),

                SizedBox(width: context.spaceMd),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              thread.threadTitle,
                              style: context.bodyLg.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: context.spaceSm),
                          Text(
                            timeAgo.toUpperCase(),
                            style: context.captionStrong.copyWith(
                              color: context.text.withOpacity(0.4),
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: context.spaceSm),
                      Text(
                        _getPreviewText(thread),
                        style: context.bodySm.copyWith(
                          color: context.muted,
                          height: 1.4,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Color> _getAvatarGradient(String title) {
    final gradients = [
      [const Color(0xFF00D9FF), const Color(0xFF0099CC)],
      [const Color(0xFF4DB6AC), const Color(0xFF26A69A)],
      [const Color(0xFF81C784), const Color(0xFF66BB6A)],
      [const Color(0xFFBA68C8), const Color(0xFFAB47BC)],
      [const Color(0xFFFF8A65), const Color(0xFFFF7043)],
      [const Color(0xFF64B5F6), const Color(0xFF42A5F5)],
      [const Color(0xFFFFD54F), const Color(0xFFFFB300)],
      [const Color(0xFFE57373), const Color(0xFFEF5350)],
    ];
    return gradients[title.hashCode.abs() % gradients.length];
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) return 'Now';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w ago';
    }
    return DateFormat('MMM d').format(dateTime);
  }

  String _getPreviewText(ChatThread thread) {
    return "Continue your conversation...";
  }

  Future<bool> _confirmDelete(BuildContext context, String title) async {
    return await showDialog(
          context: context,
          barrierColor: Colors.black.withOpacity(0.7),
          builder: (_) => AlertDialog(
            backgroundColor: context.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusLg)),
            title: Text(
              "Delete Chat?",
              style: context.titleMd,
            ),
            content: Text(
              "This will permanently delete '$title'.",
              style: context.body.copyWith(color: context.text.withOpacity(0.7)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                style: TextButton.styleFrom(
                  foregroundColor: context.text.withOpacity(0.7),
                  padding: EdgeInsets.symmetric(horizontal: context.spaceLg, vertical: context.spaceMd),
                ),
                child: Text("Cancel", style: context.body),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.danger,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: context.spaceLg, vertical: context.spaceMd),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusSm)),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text("Delete", style: context.bodyLg.copyWith(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ) ??
        false;
  }
}