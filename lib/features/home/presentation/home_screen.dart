// lib/features/home/presentation/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/core/theme/context_x.dart'; // ← Our helper extension
import 'package:syndrok/features/mood/data/mood_entry.dart';
import 'package:syndrok/features/mood/domain/mood_config.dart';
import 'package:syndrok/features/mood/presentation/providers/mood_providers.dart';
import 'package:syndrok/features/profile/presentation/profile_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final moodAsync = ref.watch(moodControllerProvider);
    final MoodEntry? latestMood = moodAsync.maybeWhen(
      data: (moods) => moods.isNotEmpty ? moods.first : null,
      orElse: () => null,
    );
    return Scaffold(
      backgroundColor: context.bg,
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString(), style: context.body)),
        data: (profile) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔥 FULL-BLEED PRIMARY HEADER
                _Header(
                  name: profile.fullName,
                  onProfileTap: () => context.push('/profile'),
                ),

                /// 🔹 Rest of content WITH padding
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CurrentMoodCard(
                      mood: latestMood,
                      onChange: () => context.push('/mood-checkin'),
                    ),

                    SizedBox(height: context.spaceLg),
                    _AffirmationCard(name: profile.fullName, mood: latestMood),

                    SizedBox(height: context.spaceXl),
                    Center(
                      child: Text(
                        '--- Relive Yourself ---',
                        style: context.titleMd,
                      ),
                    ),
                    const _QuickReliefGrid(),
                    
                    // Add bottom padding for the navigation bar
                    SizedBox(height: context.spaceXl * 2),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  final VoidCallback onProfileTap;

  const _Header({required this.name, required this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final formatted =
        '${_month(today.month)} ${today.day} · ${_weekday(today.weekday)}';

    return Container(
      color: context.primary,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + context.spaceMd,
        left: context.spaceLg,
        right: context.spaceLg,
        bottom: context.spaceMd,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onProfileTap,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: context.surface,
                  child: Text(
                    name.isNotEmpty
                        ? name
                              .split(' ')
                              .map((n) => n[0])
                              .take(2)
                              .join()
                              .toUpperCase()
                        : 'U',
                    style: context.titleMd.copyWith(color: context.text),
                  ),
                ),
                SizedBox(width: context.spaceMd),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatted.toUpperCase(),
                      style: context.captionStrong.copyWith(
                        color: context.surface.withOpacity(0.6),
                        fontSize: 12,
                        letterSpacing: 1.1,
                      ),
                    ),
                    SizedBox(height: context.spaceXs),
                    Text(
                      'Hi, ${name.split(' ').first}',
                      style: context.titleLg.copyWith(color: context.surface),
                    ),
                  ],
                ),
              ],
            ),
          ),
         
        ],
      ),
    );
  }

  static String _month(int m) => const [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ][m - 1];

  static String _weekday(int w) =>
      const ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][w - 1];
}

class _CurrentMoodCard extends StatelessWidget {
  final MoodEntry? mood;
  final VoidCallback onChange;

  const _CurrentMoodCard({required this.mood, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final config = getMoodConfig(mood?.mood);

    return Container(
      padding: EdgeInsets.all(context.spaceLg),
       decoration: BoxDecoration(
    gradient: context.secondaryGradient, 
    borderRadius: const BorderRadius.only(
    bottomLeft: Radius.circular(16),
    bottomRight: Radius.circular(16),
  ),
  ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR CURRENT MOOD',
            style: context.captionStrong.copyWith(
              color: context.surface,
              letterSpacing: 1.5,
              fontSize: 14,
            ),
          ),
          SizedBox(height: context.spaceMd),
          Container(
            padding: EdgeInsets.all(context.spaceLg),
            decoration: BoxDecoration(
              color: context.surface,
              borderRadius: BorderRadius.circular(context.theme.radiusLg),
              border: Border.all(
                color: config?.color.withOpacity(0.15) ?? context.divider,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      config?.color.withOpacity(0.08) ??
                      Colors.black.withOpacity(0.03),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Mood Icon with softer background
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: config?.color.withOpacity(0.12) ?? context.card,
                    borderRadius: BorderRadius.circular(context.theme.radiusMd),
                  ),
                  child: Icon(
                    config?.icon ?? Icons.help_outline,
                    color: config?.color ?? context.muted,
                    size: 32,
                  ),
                ),
                SizedBox(width: context.spaceMd),
                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FEELING',
                        style: context.captionStrong.copyWith(
                          color: context.muted,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: context.spaceXs),
                      Text(
                        config?.title ?? 'Not checked in',
                        style: context.title.copyWith(
                          color: config?.color ?? context.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Change Button - softer style
                Container(
                  decoration: BoxDecoration(
                    color: context.text.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(context.theme.radiusMd),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onChange,
                      borderRadius: BorderRadius.circular(
                        context.theme.radiusMd,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.spaceMd,
                          vertical: context.spaceSm,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Change',
                              style: context.body.copyWith(
                                color: context.text,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(width: context.spaceXs),
                            Icon(
                              Icons.chevron_right,
                              size: 18,
                              color: context.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AffirmationCard extends StatelessWidget {
  final String name;
  final MoodEntry? mood;

  const _AffirmationCard({required this.name, required this.mood});

  @override
  Widget build(BuildContext context) {
    final firstName = name.split(' ').first;
    final config = getMoodConfig(mood?.mood);
    final moodtitle = config?.value;
    final message = _getAffirmationMessage(firstName, moodtitle);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.spaceLg),
      child: Container(
        padding: EdgeInsets.all(context.spaceLg),
        decoration: BoxDecoration(
          gradient: context.secondaryGradient,
          borderRadius: BorderRadius.circular(context.theme.radiusMd),
          border: Border.all(
            color: const Color.fromARGB(255, 202, 247, 209),
            width: 1,
          ),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: context.body.copyWith(
            color: const Color.fromARGB(255, 252, 248, 246),
            height: 1.5,
          ),
        ),
      ),
    );
  }

  String _getAffirmationMessage(String name, String? mood) {
    print('Generating affirmation message for mood: $mood');
    if (mood == null) {
      return "Take a moment to check in with yourself, $name. How are you feeling?";
    }
    switch (mood) {
      case 'calm':
        return "That's wonderful, $name. Keep this peaceful moment with you.";
      case 'okay':
        return "Doing okay is perfectly fine, $name. We're here if you need us.";
      case 'meh':
        return "It's okay to feel this way, $name. Take things one step at a time.";
      case 'low':
        return "You're not alone, $name. We're here to support you through this.";
      case 'overwhelmed':
        return "Take a deep breath, $name. We'll get through this together.";
      default:
        return "It's okay to take things one step at a time, $name. You're not alone.";
    }
  }
}

class _QuickReliefGrid extends StatelessWidget {
  const _QuickReliefGrid();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.spaceLg),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: context.spaceMd,
        crossAxisSpacing: context.spaceMd,
        childAspectRatio: 1.25,
        children: [
          _ReliefCard(
            icon: Icons.air,
            title: 'Deep Breath',
            subtitle: 'Find your rhythm',
            color: const Color(0xFF2563EB),
            onTap: () => context.push('/breath'),
          ),
          _ReliefCard(
            icon: Icons.cloud,
            title: 'Open Up',
            subtitle: 'Let go your thoughts',
            color: const Color(0xFF7C3AED).withOpacity(0.5),
            onTap: () => context.push('/openup'),
          ),
          _ReliefCard(
            icon: Icons.chat_bubble_outline_outlined,
            title: 'Chat to Ai',
            subtitle: 'Always listening',
            color: const Color(0xFF4C1D95).withOpacity(0.5),
            onTap: () => context.push('/chat/new'),
          ),
          _ReliefCard(
            icon: Icons.waves,
            title: 'Voice Chat',
            subtitle: 'Talk it through',
            color: const Color(0xFF0E7490),
            onTap: () => context.push('/voice'),
          ),
        ],
      ),
    );
  }
}

class _ReliefCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ReliefCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.theme.radiusLg),
        child: Container(
          padding: EdgeInsets.all(context.spaceMd),
          decoration: BoxDecoration(
            color: context.surface,
            borderRadius: BorderRadius.circular(context.theme.radiusLg),
            border: Border.all(color: context.divider, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Icon container (floats above image)
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(context.theme.radiusMd),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const Spacer(),
              Text(
                title,
                style: context.bodyLg.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.text,
                ),
              ),
              SizedBox(height: context.spaceXs),
              Text(
                subtitle,
                style: context.caption.copyWith(
                  color: context.text.withOpacity(0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}