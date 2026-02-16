// lib/features/mood/presentation/widgets/emotional_breakdown_section.dart
import 'package:flutter/material.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/mood/domain/mood_config.dart';
import 'package:syndrok/features/mood/data/weekly_mood_data.dart';

class EmotionalBreakdownSection extends StatelessWidget {
  final MoodBreakdown breakdown;

  const EmotionalBreakdownSection({super.key, required this.breakdown});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: context.spaceMd),
      padding: EdgeInsets.all(context.spaceLg),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(context.radiusLg),
        border: Border.all(
    color: context.bg.withOpacity(0.15),
    width: 1,
  ),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withOpacity(0.06),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Text(
            'EMOTIONAL BREAKDOWN',
            style: context.captionStrong.copyWith(
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
            ),
          ),
          
          SizedBox(height: context.spaceLg),
          
          // Segmented progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(context.radiusFull),
            child: SizedBox(
              height: 8,
              child: _SegmentedProgressBar(breakdown: breakdown),
            ),
          ),
          
          SizedBox(height: context.spaceLg),
          
          // Mood legend grid
          _MoodLegendGrid(breakdown: breakdown),
        ],
      ),
    );
  }
}

/// Horizontal segmented progress bar
class _SegmentedProgressBar extends StatelessWidget {
  final MoodBreakdown breakdown;

  const _SegmentedProgressBar({required this.breakdown});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: breakdown.sortedItems.map((item) {
        final config = getMoodConfig(item.mood);
        final color = config?.color ?? context.muted;
        
        return Expanded(
          flex: (item.percentage * 100).round(),
          child: Container(
            color: color,
            height: 8,
          ),
        );
      }).toList(),
    );
  }
}

/// 2x2 Grid showing mood percentages
class _MoodLegendGrid extends StatelessWidget {
  final MoodBreakdown breakdown;

  const _MoodLegendGrid({required this.breakdown});

  @override
  Widget build(BuildContext context) {
    final items = breakdown.sortedItems.take(4).toList(); // Top 4 moods
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3.5,
        crossAxisSpacing: 16,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final config = getMoodConfig(item.mood);
        final color = config?.color ?? context.muted;
        
        return Row(
          children: [
            // Color indicator dot
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            
            SizedBox(width: context.spaceSm),
            
            // Mood name
            Expanded(
              child: Text(
                config?.title ?? _capitalize(item.mood),
                style: context.body.copyWith(
                  color: context.text,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            
            SizedBox(width: context.spaceXs),
            
            // Percentage
            Text(
              '${(item.percentage * 100).toStringAsFixed(0)}%',
              style: context.body.copyWith(
                color: context.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      },
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}