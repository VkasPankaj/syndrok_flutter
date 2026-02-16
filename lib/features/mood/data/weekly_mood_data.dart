// lib/features/mood/presentation/models/weekly_mood_data.dart
class WeeklyMoodData {
  final List<DailyMoodPoint> points;
  final double changePercentage;
  final String dominantMood;

  WeeklyMoodData({
    required this.points,
    required this.changePercentage,
    required this.dominantMood,
  });
}

class DailyMoodPoint {
  final DateTime date;
  final double moodScore; // 0.0 to 1.0
  final String dayLabel;

  DailyMoodPoint({
    required this.date,
    required this.moodScore,
    required this.dayLabel,
  });
}

// lib/features/mood/presentation/models/mood_breakdown.dart
class MoodBreakdown {
  final Map<String, double> distribution;
  final int totalEntries;

  MoodBreakdown({
    required this.distribution,
    required this.totalEntries,
  });

  List<MoodBreakdownItem> get sortedItems {
    return distribution.entries
        .map((e) => MoodBreakdownItem(mood: e.key, percentage: e.value))
        .toList()
      ..sort((a, b) => b.percentage.compareTo(a.percentage));
  }
}

class MoodBreakdownItem {
  final String mood;
  final double percentage;

  MoodBreakdownItem({
    required this.mood,
    required this.percentage,
  });
}