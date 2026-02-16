// lib/features/mood/presentation/mood_detail_dialog.dart
import 'package:flutter/material.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/mood/domain/mood_config.dart';
import 'package:syndrok/features/mood/data/mood_entry.dart';

/// Show mood detail as a centered dialog
void showMoodDetailDialog(BuildContext context, MoodEntry mood) {
  showDialog(
    context: context,
    barrierDismissible: true, // Tap outside to dismiss
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: _MoodDetailCard(mood: mood),
    ),
  );
}

class _MoodDetailCard extends StatelessWidget {
  final MoodEntry mood;

  const _MoodDetailCard({required this.mood});

  @override
  Widget build(BuildContext context) {
    final config = getMoodConfig(mood.mood);
    final color = config?.color ?? context.primary;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: context.spaceLg),
      constraints: const BoxConstraints(maxWidth: 450),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 40,
            spreadRadius: 5,
            offset: const Offset(0, 15),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Subtle gradient overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withOpacity(0.03),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            
            // Decorative circles
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.05),
                ),
              ),
            ),
            
            // Content
            Padding(
              padding: EdgeInsets.all(context.spaceXl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon and header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icon with animated background
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: color.withOpacity(0.2),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          config?.icon ?? Icons.sentiment_neutral,
                          color: color,
                          size: 44,
                        ),
                      ),
                      
                      SizedBox(width: context.spaceMd + 4),
                      
                      // Date and time labels
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: context.spaceXs),
                            Text(
                              _formatDateLabel(mood.timestamp),
                              style: context.caption.copyWith(
                                color: context.muted,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                            SizedBox(height: context.spaceXs + 2),
                            Text(
                              config?.title ?? _capitalize(mood.mood),
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: context.text,
                                height: 1.1,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: context.spaceXs),
                            // Time display
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 14,
                                  color: context.muted.withOpacity(0.7),
                                ),
                                SizedBox(width: context.spaceXs / 2),
                                Text(
                                  _formatTime12Hour(mood.timestamp),
                                  style: context.bodySm.copyWith(
                                    color: context.muted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: context.spaceLg + 4),
                  
                  // Note section with better styling
                  if (mood.note != null && mood.note!.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(context.spaceMd + 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: color.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        mood.note!,
                        style: context.body.copyWith(
                          color: context.text.withOpacity(0.85),
                          height: 1.7,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(context.spaceMd + 4),
                      decoration: BoxDecoration(
                        color: context.muted.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: context.muted.withOpacity(0.1),
                          width: 1,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Text(
                        'No notes for this entry',
                        style: context.body.copyWith(
                          color: context.muted.withOpacity(0.6),
                          fontStyle: FontStyle.italic,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                  
                  SizedBox(height: context.spaceXs),
                  
                  // Tap anywhere hint
                  Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: context.spaceSm),
                      child: Text(
                        'Tap outside to close',
                        style: context.caption.copyWith(
                          color: context.muted.withOpacity(0.5),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'TODAY';
    } else if (dateOnly == yesterday) {
      return 'YESTERDAY';
    } else {
      const months = [
        'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
        'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
      ];
      return '${months[date.month - 1]} ${date.day} ENTRY';
    }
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