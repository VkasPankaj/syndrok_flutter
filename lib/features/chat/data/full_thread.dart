import 'chat_message.dart';

class FullThread {
  final String id;
  final String threadId;
  final String title;
  final List<ChatMessage> messages;
  final DateTime updatedAt;

  FullThread({
    required this.id,
    required this.threadId,
    required this.title,
    required this.messages,
    required this.updatedAt,
  });

  factory FullThread.fromJson(Map<String, dynamic> json) {
    return FullThread(
      id: json['id'],
      threadId: json['threadId'],
      title: json['title'],
      messages: (json['messages'] as List)
          .map((m) => ChatMessage.fromJson(m))
          .toList(),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
