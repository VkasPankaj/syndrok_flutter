// lib/features/settings/presentation/feedback/feedback_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/settings/presentation/feedback_form_state.dart';

import 'feedback_form_controller.dart';
import 'widgets/feedback_form_widgets.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late final ProviderSubscription<String?> _errorListener;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();

    // ✅ Correct way to listen inside initState
    _errorListener = ref.listenManual<String?>(
      feedbackFormProvider.select((s) => s.errorMessage),
      (_, errorMessage) {
        if (errorMessage != null) {
          _showMessage(errorMessage, isError: true);
        }
      },
    );
  }

  @override
  void dispose() {
    _errorListener.close();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedbackFormProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (state.isSubmitting) return;

        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/settings');
        }
      },
      child: Scaffold(
        backgroundColor: context.bg,
        appBar: _buildAppBar(state),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(context.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FeedbackFormField(
                label: 'Report Type',
                child: FeedbackTypeDropdown(
                  value: state.type,
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(feedbackFormProvider.notifier).updateType(value);
                    }
                  },
                ),
              ),
              SizedBox(height: context.spaceLg + context.spaceMd),
              FeedbackFormField(
                label: 'Title',
                child: FeedbackTextField(
                  controller: _titleController,
                  hint: 'A short summary',
                  maxLines: 1,
                  onChanged: ref.read(feedbackFormProvider.notifier).updateTitle,
                ),
              ),
              SizedBox(height: context.spaceLg + context.spaceMd),
              FeedbackFormField(
                label: 'Description',
                child: FeedbackTextField(
                  controller: _descriptionController,
                  hint: 'What\'s on your mind?',
                  maxLines: 8,
                  onChanged: ref
                      .read(feedbackFormProvider.notifier)
                      .updateDescription,
                ),
              ),
              SizedBox(height: context.spaceXl + context.spaceLg),
              FeedbackSubmitButton(
                isEnabled: state.isValid,
                isLoading: state.isSubmitting,
                onPressed: _handleSubmit,
              ),
              SizedBox(height: context.spaceLg),
              const FeedbackBottomText(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(FeedbackFormState state) {
    return AppBar(
      title: Text(
        'Send Feedback',
        style: context.titleLg.copyWith(fontWeight: FontWeight.w700),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: context.text,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: state.isSubmitting
            ? null
            : () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/settings');
                }
              },
      ),
    );
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();

    final controller = ref.read(feedbackFormProvider.notifier);
    final success = await controller.submit();

    if (!mounted) return;

    if (success) {
      _showMessage(
        'Feedback sent! Thank you for helping us improve.',
        isError: false,
      );

      await Future.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;

      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/settings');
      }
    }
  }

  void _showMessage(String message, {required bool isError}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: context.body.copyWith(color: Colors.white),
        ),
        backgroundColor: isError ? context.danger : context.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.radiusMd),
        ),
        margin: EdgeInsets.all(context.spaceMd),
        duration: Duration(milliseconds: isError ? 3000 : 1500),
      ),
    );
  }
}
