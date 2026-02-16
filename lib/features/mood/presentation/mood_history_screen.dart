// lib/features/mood/presentation/mood_history_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/mood/domain/mood_config.dart';
import 'package:syndrok/features/mood/presentation/mood_calendar.dart';
import 'package:syndrok/features/mood/data/mood_entry.dart';
import 'package:syndrok/features/mood/presentation/mood_detail_screen.dart';
import 'providers/mood_providers.dart';

class MoodHistoryScreen extends ConsumerStatefulWidget {
  const MoodHistoryScreen({super.key});

  @override
  ConsumerState<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends ConsumerState<MoodHistoryScreen> {
  DateTime? _selectedDate;
  final ScrollController _scrollController = ScrollController();
  
  // For infinite scroll
  int _displayedItemCount = 20; // Initial items to show
  static const int _itemsPerLoad = 20; // Load 20 more at a time

  @override
  void initState() {
    super.initState();
    // Set today as default
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    
    // Setup infinite scroll listener
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Check if user is near bottom (within 200 pixels)
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _loadMore() {
    setState(() {
      _displayedItemCount += _itemsPerLoad;
    });
  }

  @override
  Widget build(BuildContext context) {
    final moodsAsync = ref.watch(moodControllerProvider);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: Text('Mood Insights', style: context.titleMd),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: context.text,
      ),
      body: moodsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorView(
          error: error.toString(),
          onRetry: () => ref.invalidate(moodControllerProvider),
        ),
        data: (moods) {
          if (moods.isEmpty) {
            return const _EmptyState();
          }

          // Filter moods for selected date
          final filteredMoods = _filterMoodsByDate(moods);
          final totalMoods = filteredMoods.length;
          
          // Get items to display (for infinite scroll)
          final displayMoods = filteredMoods.take(_displayedItemCount).toList();
          final hasMore = filteredMoods.length > _displayedItemCount;

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Calendar section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(context.spaceMd),
                  child: MoodCalendar(
                    moods: moods,
                    onDateSelected: _onDateSelected,
                  ),
                ),
              ),

              // Section header with filter info
              SliverToBoxAdapter(
                child: _SectionHeader(
                  selectedDate: _selectedDate,
                  moodCount: totalMoods,
                  onClearFilter: _selectedDate != null ? _clearFilter : null,
                ),
              ),

              // Mood logs list
              if (filteredMoods.isEmpty)
                SliverToBoxAdapter(
                  child: _NoMoodsForDate(_selectedDate),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: context.spaceMd),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index >= displayMoods.length) {
                          // Show loading indicator if there are more items
                          if (hasMore) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: context.spaceLg),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          return null;
                        }
                        
                        final mood = displayMoods[index];
                        return Padding(
                          padding: EdgeInsets.only(bottom: context.spaceSm),
                          child: _MoodLogCard(
                            key: ValueKey(mood.timestamp.millisecondsSinceEpoch),
                            mood: mood,
                            onTap: () => _onMoodTap(mood),
                          ),
                        );
                      },
                      childCount: displayMoods.length + (hasMore ? 1 : 0),
                    ),
                  ),
                ),

              // Bottom spacing
              SliverToBoxAdapter(
                child: SizedBox(height: context.spaceXl),
              ),
            ],
          );
        },
      ),
    );
  }

  List<MoodEntry> _filterMoodsByDate(List<MoodEntry> moods) {
    if (_selectedDate == null) return moods;

    return moods.where((mood) {
      final moodDate = mood.timestamp;
      return moodDate.year == _selectedDate!.year &&
          moodDate.month == _selectedDate!.month &&
          moodDate.day == _selectedDate!.day;
    }).toList();
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _displayedItemCount = 20; // Reset when changing date
    });
    
    // Scroll to top when date changes
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _clearFilter() {
    setState(() {
      _selectedDate = null;
      _displayedItemCount = 20; // Reset when clearing filter
    });
    
    // Scroll to top when clearing filter
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _onMoodTap(MoodEntry mood) {
    showMoodDetailDialog(context, mood);
  }

  
}

/// ---------- Section Header ----------
class _SectionHeader extends StatelessWidget {
  final DateTime? selectedDate;
  final int moodCount;
  final VoidCallback? onClearFilter;

  const _SectionHeader({
    this.selectedDate,
    required this.moodCount,
    this.onClearFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.spaceMd,
        context.spaceLg,
        context.spaceMd,
        context.spaceMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MOOD LOGS',
                  style: context.captionStrong.copyWith(
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (selectedDate != null) ...[
                  SizedBox(height: context.spaceXs / 2),
                  Text(
                    '${_formatSelectedDate(selectedDate!)} • $moodCount ${moodCount == 1 ? 'entry' : 'entries'}',
                    style: context.bodySm.copyWith(
                      color: context.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ] else ...[
                  SizedBox(height: context.spaceXs / 2),
                  Text(
                    '$moodCount total ${moodCount == 1 ? 'entry' : 'entries'}',
                    style: context.bodySm.copyWith(
                      color: context.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onClearFilter != null)
            TextButton.icon(
              onPressed: onClearFilter,
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('View All'),
              style: TextButton.styleFrom(
                foregroundColor: context.primary,
                textStyle: context.bodySm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatSelectedDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (_isSameDay(date, today)) {
      return 'Today';
    } else if (_isSameDay(date, yesterday)) {
      return 'Yesterday';
    } else {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

/// ---------- No Moods for Selected Date ----------
class _NoMoodsForDate extends StatelessWidget {
  final DateTime? selectedDate;

  const _NoMoodsForDate(this.selectedDate);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(context.spaceXl),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.event_busy,
              size: 48,
              color: context.muted.withOpacity(0.5),
            ),
            SizedBox(height: context.spaceMd),
            Text(
              'No mood logs for this date',
              style: context.body.copyWith(
                color: context.muted,
              ),
            ),
            SizedBox(height: context.spaceSm),
            Text(
              'Try selecting a different date',
              style: context.bodySm.copyWith(
                color: context.muted.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------- Error View ----------
class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.spaceXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: context.danger),
            SizedBox(height: context.spaceMd),
            Text(
              'Failed to load moods',
              style: context.titleMd.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: context.spaceSm),
            Text(
              error,
              style: context.bodySm.copyWith(color: context.muted),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.spaceLg),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: context.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------- Mood Log Card ----------
class _MoodLogCard extends StatelessWidget {
  final MoodEntry mood;
  final VoidCallback onTap;
  final VoidCallback? onMenuTap;

  const _MoodLogCard({
    super.key,
    required this.mood,
    required this.onTap,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final config = getMoodConfig(mood.mood);

    return Material(
      color: context.card,
      borderRadius: BorderRadius.circular(context.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radiusMd),
        child: Padding(
          padding: EdgeInsets.all(context.spaceMd),
          child: Row(
            children: [
              // Mood icon in colored circle
              _MoodIconCircle(
                icon: config?.icon ?? Icons.sentiment_neutral,
                color: config?.color ?? context.muted,
              ),

              SizedBox(width: context.spaceMd),

              // Mood info (name + timestamp)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      config?.title ?? _capitalize(mood.mood),
                      style: context.bodyLg.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: context.spaceXs / 2),
                    Text(
                      _formatRelativeTime(mood.timestamp),
                      style: context.bodySm.copyWith(
                        color: context.muted,
                      ),
                    ),
                    if (mood.note != null && mood.note!.isNotEmpty) ...[
                      SizedBox(height: context.spaceXs),
                      Text(
                        mood.note!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.bodySm.copyWith(
                          color: context.text.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Action buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onMenuTap != null) ...[
                    IconButton(
                      icon: Icon(
                        Icons.more_vert,
                        size: 20,
                        color: context.muted,
                      ),
                      onPressed: onMenuTap,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Options',
                    ),
                    SizedBox(width: context.spaceSm),
                  ],
                  Icon(
                    Icons.chevron_right,
                    color: context.muted,
                    size: 24,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatRelativeTime(DateTime timestamp) {
  final now = DateTime.now();

  // Strip time (00:00)
  final today = DateTime(now.year, now.month, now.day);
  final date = DateTime(
    timestamp.year,
    timestamp.month,
    timestamp.day,
  );

  final dayDiff = today.difference(date).inDays;

  if (dayDiff == 0) return 'Today • ${_formatTime12Hour(timestamp)}';
  if (dayDiff == 1) return 'Yesterday • ${_formatTime12Hour(timestamp)}';
  if (dayDiff < 7) return '$dayDiff days ago • ${_formatTime12Hour(timestamp)}';

  return '${_formatShortDate(timestamp)} • ${_formatTime12Hour(timestamp)}';
}


  String _formatShortDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  String _formatTime12Hour(DateTime time) {
    final hour = time.hour == 0
        ? 12
        : (time.hour > 12 ? time.hour - 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// ---------- Mood Icon Circle ----------
class _MoodIconCircle extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _MoodIconCircle({
    required this.icon,
    required this.color,
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: color,
        size: size * 0.5,
      ),
    );
  }
}

/// ---------- Empty State ----------
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.spaceXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: context.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.timeline_rounded,
                size: 56,
                color: context.primary.withOpacity(0.5),
              ),
            ),
            SizedBox(height: context.spaceXl),
            Text(
              "No reflections yet",
              style: context.titleMd.copyWith(
                color: context.text,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: context.spaceSm),
            Text(
              "Start tracking your mood to see\nyour emotional journey here",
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
}