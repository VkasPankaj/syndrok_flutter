class ChatFeedbackRequest {
  final String threadId;
  final String userMessage;
  final String aiResponse;
  final String category;
  final String? details;

  ChatFeedbackRequest({
    required this.threadId,
    required this.userMessage,
    required this.aiResponse,
    required this.category,
    this.details,
  });

  Map<String, dynamic> toJson() => {
        "threadId": threadId,
        "userMessage": userMessage,
        "reportedMessage": aiResponse,
        "reason": category,
        "customReason": details,
      };
}
