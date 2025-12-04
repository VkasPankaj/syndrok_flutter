class StreamInitResponse {
  final String threadId;
  final String itemId;
  final String streamToken;

  StreamInitResponse({
    required this.threadId,
    required this.itemId,
    required this.streamToken,
  });

  factory StreamInitResponse.fromJson(Map<String, dynamic> json) {
    return StreamInitResponse(
      threadId: json['threadId'],
      itemId: json['itemId'],
      streamToken: json['streamToken'],
    );
  }
}
