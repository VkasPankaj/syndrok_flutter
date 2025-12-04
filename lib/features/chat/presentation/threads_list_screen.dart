import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

    // Filter threads based on search
    final filteredThreads = localThreads.where((thread) {
      return thread.threadTitle
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();

    // Group threads by time period
    final groupedThreads = _groupThreadsByTime(filteredThreads);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      floatingActionButton: _buildFABs(context),
      body: asyncData.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text("Error: $err")),
        data: (_) {
          if (localThreads.isEmpty) {
            return const Center(
              child: Text(
                "No chats yet",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }

          return Column(
            children: [
              // Search bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Search past chats",
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ),

              // Chat list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _getTotalItemCount(groupedThreads),
                  itemBuilder: (context, index) {
                    return _buildItem(context, groupedThreads, index);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Map<String, List<ChatThread>> _groupThreadsByTime(List<ChatThread> threads) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final thisWeek = today.subtract(const Duration(days: 7));

    Map<String, List<ChatThread>> groups = {
      'Today': [],
      'This week': [],
      'Older': [],
    };

    for (var thread in threads) {
      final threadDate = thread.lastMessageAt;
      final date = DateTime(
        threadDate.year,
        threadDate.month,
        threadDate.day,
      );

      if (date.isAtSameMomentAs(today)) {
        groups['Today']!.add(thread);
      } else if (date.isAfter(thisWeek)) {
        groups['This week']!.add(thread);
      } else {
        groups['Older']!.add(thread);
      }
    }

    // Remove empty groups
    groups.removeWhere((key, value) => value.isEmpty);
    return groups;
  }

  int _getTotalItemCount(Map<String, List<ChatThread>> groups) {
    int count = 0;
    for (var entry in groups.entries) {
      count++; // Header
      count += entry.value.length; // Items
    }
    return count;
  }

  Widget _buildItem(
    BuildContext context,
    Map<String, List<ChatThread>> groups,
    int index,
  ) {
    int currentIndex = 0;

    for (var entry in groups.entries) {
      // Header
      if (currentIndex == index) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            entry.key,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        );
      }
      currentIndex++;

      // Items
      for (var thread in entry.value) {
        if (currentIndex == index) {
          return _buildThreadCard(context, thread, entry.key);
        }
        currentIndex++;
      }
    }

    return const SizedBox.shrink();
  }

  Widget _buildThreadCard(
    BuildContext context,
    ChatThread thread,
    String group,
  ) {
    final index = localThreads.indexOf(thread);

    return Dismissible(
      key: ValueKey(thread.threadId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDelete(context, thread.threadTitle),
      onDismissed: (_) async {
        setState(() {
          localThreads.removeAt(index);
        });

        final ok = await ref
            .read(deleteThreadProvider)
            .deleteThread(thread.threadId);

        if (!ok) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Delete failed")),
            );
          }
          setState(() {
            localThreads.insert(index, thread);
          });
        }

        ref.invalidate(threadsProvider);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => context.go('/chat/${thread.threadId}'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar circle
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _getAvatarColor(thread.threadTitle),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      thread.threadTitle[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                thread.threadTitle,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 4),

                        // Status badges
                       

                        const SizedBox(height: 8),

          
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  Color _getAvatarColor(String title) {
    final colors = [
      const Color(0xFF4DB6AC),
      const Color(0xFF81C784),
      const Color(0xFF64B5F6),
      const Color(0xFFBA68C8),
      const Color(0xFFFF8A65),
    ];
    return colors[title.hashCode % colors.length];
  }


  Future<bool> _confirmDelete(BuildContext context, String title) async {
    return await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          "Delete Chat?",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text("This will permanently delete '$title'."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              "Cancel",
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFABs(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: "voiceFab",
          onPressed: () {
            context.push("/voice");
          },
          backgroundColor: Colors.deepPurple,
          child: const Icon(Icons.mic, color: Colors.white),
        ),
        const SizedBox(height: 12),
        FloatingActionButton(
          heroTag: "newChatFab",
          onPressed: () {
            context.push("/chat/new");
          },
          backgroundColor: const Color(0xFF4DB6AC),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ],
    );
  }
}