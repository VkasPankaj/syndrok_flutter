class AppFeedbackRequest {
  final String type;
  final String title;
  final String description;
  final String? pageUrl;
  final String? userAgent;

  AppFeedbackRequest({
    required this.type,
    required this.title,
    required this.description,
    this.pageUrl,
    this.userAgent,
  });

  Map<String, dynamic> toJson() => {
        "type": type,
        "title": title,
        "description": description,
        "pageUrl": pageUrl,
        "userAgent": userAgent,
      };
}
