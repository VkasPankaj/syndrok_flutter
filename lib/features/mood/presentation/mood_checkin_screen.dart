// lib/features/mood/presentation/mood_checkin_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/theme/context_x.dart'; // ← Our theme extension
import 'package:syndrok/features/mood/domain/mood_config.dart';
import 'package:syndrok/features/mood/presentation/mood_note_sheet.dart';
import '../data/mood_entry.dart';
import 'providers/mood_providers.dart';

class MoodCheckinScreen extends ConsumerStatefulWidget {
  const MoodCheckinScreen({super.key, this.threadId});

  final String? threadId;

  @override
  ConsumerState<MoodCheckinScreen> createState() => _MoodCheckinScreenState();
}

class _MoodCheckinScreenState extends ConsumerState<MoodCheckinScreen> {
  String? selectedMood;
  final moods = moodConfigs;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: context.text),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.spaceLg),
            child: Column(
              children: [
                Text(
                  'How are you feeling\nright now?',
                  textAlign: TextAlign.center,
                  style: context.headline.copyWith(height: 1.2),
                ),
                SizedBox(height: context.spaceMd),
                Text(
                  'Take a moment to check in with yourself.',
                  style: context.body.copyWith(color: context.muted),
                ),
              ],
            ),
          ),
          SizedBox(height: context.spaceXl),

          // Mood Cards
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: context.spaceLg),
              itemCount: moods.length,
              itemBuilder: (context, index) {
                final mood = moods[index];
                final isSelected = selectedMood == mood.value;

                return Padding(
                  padding: EdgeInsets.only(bottom: context.spaceMd),
                  child: GestureDetector(
                    onTap: () => setState(() => selectedMood = mood.value),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.all(context.spaceLg),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? mood.color.withOpacity(0.15)
                            : context.surface,
                        borderRadius: BorderRadius.circular(context.radiusLg),
                        border: Border.all(
                          color: isSelected ? mood.color : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Mood Icon
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: mood.color,
                              borderRadius: BorderRadius.circular(context.radiusMd),
                            ),
                            child: Icon(
                              mood.icon,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          SizedBox(width: context.spaceMd),

                          // Text Content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mood.title,
                                  style: context.titleMd,
                                ),
                                SizedBox(height: context.spaceXs),
                                Text(
                                  mood.description,
                                  style: context.bodySm.copyWith(color: context.muted),
                                ),
                              ],
                            ),
                          ),

                          // Selection Indicator
                          if (isSelected)
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: mood.color,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check, color: Colors.white, size: 18),
                            )
                          else
                            Icon(Icons.chevron_right, color: context.muted, size: 24),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom Actions
          Padding(
            padding: EdgeInsets.all(context.spaceLg),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: selectedMood == null ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.primary,
                      disabledBackgroundColor: context.disabled,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.radiusMd),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Confirm Selection',
                      style: context.bodyLg.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selectedMood == null ? context.muted : Colors.white,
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

  Future<void> _submit() async {
  if (selectedMood == null) return;

  final note = await showModalBottomSheet<String?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.bg,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.radiusLg),
      ),
    ),
    builder: (_) => const MoodNoteSheet(),
  );

  // User backed out completely
  if (!mounted) return;

  final entry = MoodEntry(
    timestamp: DateTime.now(),
    mood: selectedMood!,
    note: note,
    linkedThreadId: widget.threadId,
  );

  await ref.read(moodControllerProvider.notifier).addMood(entry);

  Navigator.pop(context);

   ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Mood logged: ${moods.firstWhere((m) => m.value == selectedMood).title}',
          style: context.body,
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        backgroundColor: context.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusMd)),
      ),
    );
}
}