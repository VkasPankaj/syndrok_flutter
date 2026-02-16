class MoodEntry {
  final DateTime timestamp; // ALWAYS local time in UI
  final String mood;
  final String? note;
  final String? linkedThreadId;

  MoodEntry({
    required this.timestamp,
    required this.mood,
    this.note,
    this.linkedThreadId,
  });

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    final raw =
        json['createdAt'] ??
        json['timestamp'] ??
        DateTime.now().toIso8601String();

    final parsed = DateTime.parse(raw);

    return MoodEntry(
      timestamp: parsed.isUtc ? parsed.toLocal() : parsed,
      mood: json['mood'] ?? 'unknown',
      note: json['note'],
      linkedThreadId: json['linkedThreadId'],
    );
  }

  Map<String, dynamic> toJson() => {
        // Send UTC-safe ISO string
        'createdAt': timestamp.toUtc().toIso8601String(),
        'mood': mood,
        'note': note,
        'linkedThreadId': linkedThreadId,
      };
}
