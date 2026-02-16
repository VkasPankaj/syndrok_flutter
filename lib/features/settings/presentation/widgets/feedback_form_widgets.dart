// lib/features/settings/presentation/feedback/widgets/feedback_form_widgets.dart
import 'package:flutter/material.dart';
import 'package:syndrok/core/theme/context_x.dart';

class FeedbackFormField extends StatelessWidget {
  final String label;
  final Widget child;

  const FeedbackFormField({
    super.key,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.bodySm.copyWith(
            color: context.muted,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        SizedBox(height: context.spaceSm),
        child,
      ],
    );
  }
}

class FeedbackTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final ValueChanged<String> onChanged;

  const FeedbackTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.maxLines,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(context.radiusLg),
        border: Border.all(
          color: context.text.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        onChanged: onChanged,
        style: context.bodyLg.copyWith(height: 1.5),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: context.bodyLg.copyWith(
            color: context.hint.withOpacity(0.4),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(context.spaceLg),
        ),
      ),
    );
  }
}

class FeedbackTypeDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;

  const FeedbackTypeDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  static const List<DropdownMenuItem<String>> _items = [
    DropdownMenuItem(value: "bug", child: Text("Bug Report")),
    DropdownMenuItem(value: "feature", child: Text("Feature Request")),
    DropdownMenuItem(value: "improvement", child: Text("Improvement")),
    DropdownMenuItem(value: "other", child: Text("Other")),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(context.radiusLg),
        border: Border.all(
          color: context.text.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        items: _items,
        onChanged: onChanged,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.spaceLg,
            vertical: context.spaceMd + 2,
          ),
        ),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: context.muted,
        ),
        style: context.bodyLg.copyWith(
          color: context.text,
          fontWeight: FontWeight.w600,
        ),
        dropdownColor: context.surface,
      ),
    );
  }
}

class FeedbackSubmitButton extends StatelessWidget {
  final bool isEnabled;
  final bool isLoading;
  final VoidCallback onPressed;

  const FeedbackSubmitButton({
    super.key,
    required this.isEnabled,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: isEnabled && !isLoading ? context.primary : context.inactive,
        borderRadius: BorderRadius.circular(context.radiusLg),
        boxShadow: isEnabled && !isLoading
            ? [
                BoxShadow(
                  color: context.primary.withOpacity(0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled && !isLoading ? onPressed : null,
          borderRadius: BorderRadius.circular(context.radiusLg),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Send Feedback',
                        style: context.bodyLg.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isEnabled ? Colors.white : context.muted,
                        ),
                      ),
                      SizedBox(width: context.spaceSm),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: isEnabled ? Colors.white : context.muted,
                        size: 20,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class FeedbackBottomText extends StatelessWidget {
  const FeedbackBottomText({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.spaceMd),
        child: Text(
          'Your insights help us build a kinder, more supportive environment.',
          textAlign: TextAlign.center,
          style: context.bodySm.copyWith(
            color: context.muted.withOpacity(0.7),
            height: 1.5,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}