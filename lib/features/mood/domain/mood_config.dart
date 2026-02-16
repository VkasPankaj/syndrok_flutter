import 'package:flutter/material.dart';

class MoodConfig {
  final String value;
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const MoodConfig({
    required this.value,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });
}

const moodConfigs = [
  MoodConfig(
    value: 'overwhelmed',
    icon: Icons.cloud,
    color: Color(0xFF4A5A8A),
    title: 'Heavy',
    description: 'Feeling burdened or weighed down',
  ),
  MoodConfig(
    value: 'okay',
    icon: Icons.sentiment_satisfied,
    color: Color(0xFF2D8B7A),
    title: 'Okay',
    description: 'Doing alright, steady and balanced',
  ),
  MoodConfig(
    value: 'meh',
    icon: Icons.bolt,
    color: Color(0xFFD97536),
    title: 'Anxious',
    description: 'Restless, worried, or overthinking',
  ),
  MoodConfig(
    value: 'calm',
    icon: Icons.water_drop,
    color: Color(0xFF4A7BA7),
    title: 'Calm',
    description: 'Peaceful, relaxed, and centered',
  ),
  MoodConfig(
    value: 'low',
    icon: Icons.cloud_outlined,
    color: Color(0xFF7B68A6),
    title: 'Lonely',
    description: 'Seeking connection or quietness',
  ),
];

MoodConfig? getMoodConfig(String? value) {
  if (value == null) return null;
  return moodConfigs.firstWhere(
    (m) => m.value == value,
    orElse: () => moodConfigs.first,
  );
}
