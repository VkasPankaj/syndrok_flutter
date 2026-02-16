// lib/features/settings/presentation/feedback/feedback_form_state.dart
import 'package:flutter/foundation.dart';

@immutable
class FeedbackFormState {
  final String type;
  final String title;
  final String description;
  final bool isSubmitting;
  final String? errorMessage;

  const FeedbackFormState({
    this.type = 'bug',
    this.title = '',
    this.description = '',
    this.isSubmitting = false,
    this.errorMessage,
  });

  bool get isValid => title.trim().isNotEmpty && description.trim().isNotEmpty;
  
  bool get hasError => errorMessage != null;

  FeedbackFormState copyWith({
    String? type,
    String? title,
    String? description,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return FeedbackFormState(
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is FeedbackFormState &&
      other.type == type &&
      other.title == title &&
      other.description == description &&
      other.isSubmitting == isSubmitting &&
      other.errorMessage == errorMessage;
  }

  @override
  int get hashCode {
    return type.hashCode ^
      title.hashCode ^
      description.hashCode ^
      isSubmitting.hashCode ^
      errorMessage.hashCode;
  }
}