// lib/features/mood/presentation/providers/mood_insights_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:syndrok/features/mood/presentation/providers/mood_providers.dart';

enum TimeRange { week, month, year, custom }

class MoodInsightsState {
  final TimeRange timeRange;
  final DateTime startDate;
  final DateTime endDate;
  final bool comparisonMode;
  final DateTime? comparisonStartDate;
  final DateTime? comparisonEndDate;

  MoodInsightsState({
    required this.timeRange,
    required this.startDate,
    required this.endDate,
    this.comparisonMode = false,
    this.comparisonStartDate,
    this.comparisonEndDate,
  });

  MoodInsightsState copyWith({
    TimeRange? timeRange,
    DateTime? startDate,
    DateTime? endDate,
    bool? comparisonMode,
    DateTime? comparisonStartDate,
    DateTime? comparisonEndDate,
  }) {
    return MoodInsightsState(
      timeRange: timeRange ?? this.timeRange,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      comparisonMode: comparisonMode ?? this.comparisonMode,
      comparisonStartDate: comparisonStartDate ?? this.comparisonStartDate,
      comparisonEndDate: comparisonEndDate ?? this.comparisonEndDate,
    );
  }

  // Helper getters
  int get daysInRange => endDate.difference(startDate).inDays + 1;
  
  bool get isCurrentPeriod {
    final now = DateTime.now();
    return endDate.isAfter(now.subtract(const Duration(days: 1)));
  }
}

class MoodInsightsNotifier extends StateNotifier<MoodInsightsState> {
  MoodInsightsNotifier()
      : super(MoodInsightsState(
          timeRange: TimeRange.week,
          startDate: DateTime.now().subtract(const Duration(days: 6)),
          endDate: DateTime.now(),
        ));

  void setTimeRange(TimeRange range) {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate = now;

    switch (range) {
      case TimeRange.week:
        startDate = now.subtract(const Duration(days: 6));
        break;
      case TimeRange.month:
        startDate = DateTime(now.year, now.month, 1);
        endDate = DateTime(now.year, now.month + 1, 0);
        break;
      case TimeRange.year:
        startDate = DateTime(now.year, 1, 1);
        endDate = DateTime(now.year, 12, 31);
        break;
      case TimeRange.custom:
        return; // Handled by setCustomRange
    }

    state = state.copyWith(
      timeRange: range,
      startDate: startDate,
      endDate: endDate,
      comparisonMode: false,
    );
  }

  void setCustomRange(DateTime start, DateTime end) {
    state = state.copyWith(
      timeRange: TimeRange.custom,
      startDate: start,
      endDate: end,
    );
  }

  void toggleComparisonMode() {
    if (!state.comparisonMode) {
      // Enable comparison - set comparison dates to previous period
      final duration = state.endDate.difference(state.startDate);
      final comparisonEnd = state.startDate.subtract(const Duration(days: 1));
      final comparisonStart = comparisonEnd.subtract(duration);

      state = state.copyWith(
        comparisonMode: true,
        comparisonStartDate: comparisonStart,
        comparisonEndDate: comparisonEnd,
      );
    } else {
      // Disable comparison
      state = state.copyWith(
        comparisonMode: false,
        comparisonStartDate: null,
        comparisonEndDate: null,
      );
    }
  }

  void setComparisonRange(DateTime start, DateTime end) {
    state = state.copyWith(
      comparisonStartDate: start,
      comparisonEndDate: end,
    );
  }

  void navigateToPreviousPeriod() {
    final duration = state.endDate.difference(state.startDate);
    final newEnd = state.startDate.subtract(const Duration(days: 1));
    final newStart = newEnd.subtract(duration);

    state = state.copyWith(
      startDate: newStart,
      endDate: newEnd,
    );
  }

  void navigateToNextPeriod() {
    final duration = state.endDate.difference(state.startDate);
    final newStart = state.endDate.add(const Duration(days: 1));
    final newEnd = newStart.add(duration);

    // Don't allow future dates
    final now = DateTime.now();
    if (newEnd.isAfter(now)) {
      return;
    }

    state = state.copyWith(
      startDate: newStart,
      endDate: newEnd,
    );
  }
}

final moodInsightsStateProvider =
    StateNotifierProvider<MoodInsightsNotifier, MoodInsightsState>((ref) {
  return MoodInsightsNotifier();
});

// Filtered moods provider
final filteredMoodsProvider = Provider.family<List<dynamic>, DateRange>((ref, dateRange) {
  final allMoods = ref.watch(moodControllerProvider).value ?? [];
  
  return allMoods.where((mood) {
    final timestamp = mood.timestamp;
    return timestamp.isAfter(dateRange.start.subtract(const Duration(days: 1))) &&
           timestamp.isBefore(dateRange.end.add(const Duration(days: 1)));
  }).toList();
});

class DateRange {
  final DateTime start;
  final DateTime end;

  DateRange(this.start, this.end);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateRange &&
          runtimeType == other.runtimeType &&
          start == other.start &&
          end == other.end;

  @override
  int get hashCode => start.hashCode ^ end.hashCode;
}