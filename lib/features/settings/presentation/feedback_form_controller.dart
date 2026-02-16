// lib/features/settings/presentation/feedback/feedback_form_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:syndrok/features/settings/data/app_feedback.dart';
import 'package:syndrok/features/settings/settings_controller.dart';
import 'feedback_form_state.dart';

final feedbackFormProvider = StateNotifierProvider.autoDispose<FeedbackFormController, FeedbackFormState>(
  (ref) => FeedbackFormController(ref),
);

class FeedbackFormController extends StateNotifier<FeedbackFormState> {
  final Ref _ref;

  FeedbackFormController(this._ref) : super(const FeedbackFormState());

  void updateType(String type) {
    state = state.copyWith(type: type, errorMessage: null);
  }

  void updateTitle(String title) {
    state = state.copyWith(title: title, errorMessage: null);
  }

  void updateDescription(String description) {
    state = state.copyWith(description: description, errorMessage: null);
  }

  Future<bool> submit() async {
    if (!state.isValid) {
      state = state.copyWith(
        errorMessage: 'Please fill in all required fields',
      );
      return false;
    }

    state = state.copyWith(isSubmitting: true, errorMessage: null);

    try {
      final request = AppFeedbackRequest(
        type: state.type,
        title: state.title.trim(),
        description: state.description.trim(),
      );

      await _ref.read(appFeedbackProvider).send(request);

      // Reset form on success
      state = const FeedbackFormState();
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to send feedback. Please try again.',
      );
      return false;
    }
  }

  void reset() {
    state = const FeedbackFormState();
  }
}