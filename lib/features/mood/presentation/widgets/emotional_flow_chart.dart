// lib/features/mood/presentation/widgets/emotional_flow_chart.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/mood/data/weekly_mood_data.dart';

class EmotionalFlowChart extends StatelessWidget {
  final WeeklyMoodData data;

  const EmotionalFlowChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return LineChart(
      _buildChartData(context),
      duration: const Duration(milliseconds: 250),
    );
  }

  LineChartData _buildChartData(BuildContext context) {
    return LineChartData(
      // Grid styling
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 0.25,
        getDrawingHorizontalLine: (value) => FlLine(
          color: context.divider.withOpacity(0.3),
          strokeWidth: 1,
        ),
      ),
      
      // Remove borders
      borderData: FlBorderData(show: false),
      
      // Title/labels configuration
      titlesData: FlTitlesData(
        // Bottom titles (MON, TUE, etc.)
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            interval: 1,
            getTitlesWidget: (value, meta) {
              if (value.toInt() < 0 || value.toInt() >= data.points.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: EdgeInsets.only(top: context.spaceSm),
                child: Text(
                  data.points[value.toInt()].dayLabel,
                  style: context.caption.copyWith(
                    color: context.muted,
                    fontSize: 10,
                  ),
                ),
              );
            },
          ),
        ),
        
        // Hide other titles
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      
      // Touch interaction
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => context.card,
          tooltipBorderRadius: BorderRadius.circular(context.radiusSm),
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final point = data.points[spot.x.toInt()];
              return LineTooltipItem(
                '${point.dayLabel}\n${_getMoodLabel(point.moodScore)}',
                context.bodySm.copyWith(
                  color: context.text,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList();
          },
        ),
      ),
      
      // Y-axis range
      minY: 0,
      maxY: 1,
      
      // X-axis range
      minX: 0,
      maxX: (data.points.length - 1).toDouble(),
      
      // Line data
      lineBarsData: [
        LineChartBarData(
          spots: data.points.asMap().entries.map((entry) {
            return FlSpot(entry.key.toDouble(), entry.value.moodScore);
          }).toList(),
          
          // Smooth curve
          isCurved: true,
          curveSmoothness: 0.35,
          
          // Line styling
          color: context.primary,
          barWidth: 3,
          
          // Gradient fill under curve
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                context.primary.withOpacity(0.3),
                context.primary.withOpacity(0.05),
              ],
            ),
          ),
          
          // Dot styling
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 4,
                color: context.primary,
                strokeWidth: 2,
                strokeColor: context.card,
              );
            },
          ),
        ),
      ],
    );
  }

  String _getMoodLabel(double score) {
    if (score >= 0.8) return 'Great';
    if (score >= 0.6) return 'Good';
    if (score >= 0.4) return 'Okay';
    if (score >= 0.2) return 'Low';
    return 'Struggling';
  }
}