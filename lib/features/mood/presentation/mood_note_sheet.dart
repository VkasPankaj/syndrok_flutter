// lib/features/mood/presentation/mood_note_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syndrok/core/theme/context_x.dart';

class MoodNoteSheet extends StatefulWidget {
  const MoodNoteSheet({super.key});

  @override
  State<MoodNoteSheet> createState() => _MoodNoteSheetState();
}

class _MoodNoteSheetState extends State<MoodNoteSheet> {
  final _controller = TextEditingController();
  static const int maxCharacters = 250;
  int _characterCount = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateCharacterCount);
  }

  @override
  void dispose() {
    _controller.removeListener(_updateCharacterCount);
    _controller.dispose();
    super.dispose();
  }

  void _updateCharacterCount() {
    setState(() {
      _characterCount = _controller.text.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isNearLimit = _characterCount >= maxCharacters * 0.8; // 80% threshold
    final isAtLimit = _characterCount >= maxCharacters;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.spaceLg,
        context.spaceLg,
        context.spaceLg,
        MediaQuery.of(context).viewInsets.bottom + context.spaceLg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Want to add a note?',
            style: context.titleLg,
          ),
          SizedBox(height: context.spaceSm),
          Text(
            'You can write a few words about why you\'re feeling this way.',
            style: context.body.copyWith(color: context.muted),
          ),
          SizedBox(height: context.spaceMd),

          TextField(
            controller: _controller,
            maxLines: 4,
            maxLength: maxCharacters,
            textCapitalization: TextCapitalization.sentences,
            buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
              // Return null to hide the default counter
              return null;
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: context.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(context.radiusMd),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          // Character counter
          SizedBox(height: context.spaceXs),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$_characterCount/$maxCharacters characters',
              style: context.caption.copyWith(
                color: isAtLimit
                    ? context.danger
                    : isNearLimit
                        ? Colors.orange
                        : context.muted,
                fontWeight: isNearLimit ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),

          SizedBox(height: context.spaceLg),

          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context, null),
                  child: Text('Skip', style: context.body),
                ),
              ),
              SizedBox(width: context.spaceSm),
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pop(context, _controller.text.trim().isEmpty
                          ? null
                          : _controller.text.trim()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radiusMd),
                    ),
                  ),
                  child: Text('Confirm', style: context.bodyLg.copyWith(color: context.textDark)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}