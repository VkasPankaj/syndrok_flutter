class ChatThread {
  final String id;
  final String threadId;
  final String threadTitle;
  final String preview;
  final int messageCount;
  final DateTime lastMessageAt;

  ChatThread({
    required this.id,
    required this.threadId,
    required this.threadTitle,
    required this.preview,
    required this.messageCount,
    required this.lastMessageAt,
  });

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    return ChatThread(
      id: json['id'],
      threadId: json['threadId'],
      threadTitle: json['title'],
      preview: json['preview'] ?? "",
      messageCount: json['messageCount'] ?? 0,
      lastMessageAt: DateTime.parse(json['lastMessageAt']),
    );
  }
}
