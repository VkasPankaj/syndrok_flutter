// lib/features/mood/presentation/widgets/weekly_trends_section.dart
import 'package:flutter/material.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/mood/data/weekly_mood_data.dart';
import 'package:syndrok/features/mood/presentation/widgets/emotional_flow_chart.dart';

class WeeklyTrendsSection extends StatelessWidget {
  final WeeklyMoodData data;

  const WeeklyTrendsSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
       padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + context.spaceMd,
        left: context.spaceLg,
        right: context.spaceLg,
        bottom: context.spaceMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Text(
            'Emotional Flow',
            style: context.titleLg.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          SizedBox(height: context.spaceMd),

          // Header with insight badge (OUTSIDE CARD)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'WEEKLY TRENDS',
                style: context.captionStrong.copyWith(
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              _InsightBadge(
                icon: data.changePercentage >= 0
                    ? Icons.trending_up
                    : Icons.trending_down,
                text: '${data.changePercentage >= 0 ? '+' : ''}'
                    '${data.changePercentage.toStringAsFixed(0)}% '
                    '${data.dominantMood}',
                isPositive: data.changePercentage >= 0,
              ),
            ],
          ),

          SizedBox(height: context.spaceMd),

          // Title (OUTSIDE CARD)
         
          // Graph Card (ONLY THIS IS CARD)
          Container(
            height: 200,
            padding: EdgeInsets.all(context.spaceMd),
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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.radiusLg),
              child: EmotionalFlowChart(data: data),
            ),
          ),
        ],
      ),
    );
  }
}

/// Insight badge (e.g., "+12% Calm")
class _InsightBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isPositive;

  const _InsightBadge({
    required this.icon,
    required this.text,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    final color = isPositive ? context.success : context.danger;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.spaceSm,
        vertical: context.spaceXs,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(context.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          SizedBox(width: context.spaceXs / 2),
          Text(
            text,
            style: context.bodySm.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}