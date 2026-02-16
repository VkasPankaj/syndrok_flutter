// lib/features/mood/presentation/mood_insights_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/mood/data/weekly_mood_data.dart';
import 'package:syndrok/features/mood/presentation/widgets/weekly_trends_section.dart';
import 'providers/mood_providers.dart';
import 'widgets/emotional_breakdown_section.dart';

class MoodInsightsScreen extends ConsumerWidget {
  const MoodInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moodsAsync = ref.watch(moodControllerProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      },
      child: Scaffold(
        backgroundColor: context.bg,
        body: moodsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _ErrorState(error: e.toString()),
          data: (moods) {
            if (moods.isEmpty) {
              return _EmptyInsightsState(context);
            }
      
            // Process data for analytics
            final weeklyData = _computeWeeklyData(moods);
            final breakdown = _computeBreakdown(moods);
      
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Weekly Trends Chart
                  WeeklyTrendsSection(data: weeklyData),
                  
                  SizedBox(height: context.spaceXl),
                  
                  // Emotional Breakdown
                  EmotionalBreakdownSection(breakdown: breakdown),
                  
                  SizedBox(height: context.spaceXl),
                  
Padding(
  padding: EdgeInsets.symmetric(horizontal: context.spaceMd),
  child: moodHistoryCard(context),
),                  SizedBox(height: context.spaceXl),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  

  // Data processing methods (see below)
 // lib/features/mood/presentation/mood_insights_screen.dart (continued)

WeeklyMoodData _computeWeeklyData(List<dynamic> moods) {
  final now = DateTime.now();
  final weekAgo = now.subtract(const Duration(days: 6));
  
  // Group moods by day
  final moodsByDay = <DateTime, List<double>>{};
  
  for (final mood in moods) {
    final date = DateTime(
      mood.timestamp.year,
      mood.timestamp.month,
      mood.timestamp.day,
    );
    
    if (date.isAfter(weekAgo.subtract(const Duration(days: 1)))) {
      moodsByDay.putIfAbsent(date, () => []);
      moodsByDay[date]!.add(_getMoodScore(mood.mood));
    }
  }
  
  // Create 7-day data points
  final points = <DailyMoodPoint>[];
  for (int i = 0; i < 7; i++) {
    final date = weekAgo.add(Duration(days: i));
    final dayDate = DateTime(date.year, date.month, date.day);
    
    final scores = moodsByDay[dayDate] ?? [];
    final avgScore = scores.isEmpty 
        ? 0.5 
        : scores.reduce((a, b) => a + b) / scores.length;
    
    points.add(DailyMoodPoint(
      date: dayDate,
      moodScore: avgScore,
      dayLabel: _getDayLabel(dayDate.weekday),
    ));
  }
  
  // Calculate trend
  final firstHalf = points.take(3).map((p) => p.moodScore).reduce((a, b) => a + b) / 3;
  final secondHalf = points.skip(4).map((p) => p.moodScore).reduce((a, b) => a + b) / 3;
  final change = ((secondHalf - firstHalf) / firstHalf) * 100;
  
  // Determine dominant mood
  final recentMoods = moods.where((m) {
    final diff = now.difference(m.timestamp).inDays;
    return diff <= 7;
  }).toList();
  
  final moodCounts = <String, int>{};
  for (final mood in recentMoods) {
    moodCounts[mood.mood] = (moodCounts[mood.mood] ?? 0) + 1;
  }
  
  final dominantMood = moodCounts.entries
      .reduce((a, b) => a.value > b.value ? a : b)
      .key;
  
  return WeeklyMoodData(
    points: points,
    changePercentage: change,
    dominantMood: _capitalize(dominantMood),
  );
}

MoodBreakdown _computeBreakdown(List<dynamic> moods) {
  final moodCounts = <String, int>{};
  
  for (final mood in moods) {
    moodCounts[mood.mood] = (moodCounts[mood.mood] ?? 0) + 1;
  }
  
  final total = moods.length;
  final distribution = moodCounts.map(
    (mood, count) => MapEntry(mood, count / total),
  );
  
  return MoodBreakdown(
    distribution: distribution,
    totalEntries: total,
  );
}

double _getMoodScore(String mood) {
  const scores = {
    'happy': 1.0,
    'calm': 0.8,
    'okay': 0.5,
    'anxious': 0.3,
    'sad': 0.2,
    'heavy': 0.1,
  };
  return scores[mood.toLowerCase()] ?? 0.5;
}

String _getDayLabel(int weekday) {
  const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  return labels[weekday - 1];
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
Widget moodHistoryCard(BuildContext context) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(context.radiusLg),
      onTap: () {
        context.push('/mood/history');
      },
      child: Ink(
        padding: EdgeInsets.all(context.spaceLg),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(context.radiusLg),
          border: Border.all(
            color: context.primary.withOpacity(0.15),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon Bubble
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    context.primary.withOpacity(0.9),
                    context.primary.withOpacity(0.4),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(context.radiusMd),
              ),
              child: const Icon(
                Icons.history_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),

            SizedBox(width: context.spaceMd),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Mood History",
                    style: context.titleMd.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: context.spaceXs),
                  Text(
                    "View your past moods & journal entries",
                    style: context.bodySm.copyWith(
                      color: context.muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: context.muted,
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _EmptyInsightsState(BuildContext context) {
  return Center(
    child: Padding(
      padding: EdgeInsets.all(context.spaceXl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  context.primary.withOpacity(0.2),
                  context.primary.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.insights_rounded,
              size: 64,
              color: context.primary,
            ),
          ),
          SizedBox(height: context.spaceXl),
          Text(
            "Start Your Journey",
            style: context.titleLg.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: context.spaceSm),
          Text(
            "Track at least 3 moods to see\nyour emotional insights",
            textAlign: TextAlign.center,
            style: context.body.copyWith(
              color: context.muted,
              height: 1.5,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  final String error;

  const _ErrorState({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: context.danger),
          SizedBox(height: context.spaceMd),
          Text(
            'Failed to load insights',
            style: context.titleMd.copyWith(color: context.text),
          ),
          SizedBox(height: context.spaceSm),
          Text(
            error,
            style: context.bodySm.copyWith(color: context.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}