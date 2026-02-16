// core/auth/session_invalidator.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/features/auth/presentation/auth_providers.dart';
class SessionInvalidator {
  SessionInvalidator(this._ref);

  final Ref _ref;

  void invalidate() {
    _ref.read(authStatusProvider.notifier).logout();
  }
}

final sessionInvalidatorProvider =
    Provider<SessionInvalidator>((ref) {
  return SessionInvalidator(ref);
});
