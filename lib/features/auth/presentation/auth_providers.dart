import 'package:flutter_riverpod/legacy.dart';

import 'auth_state.dart';

/// In Phase 1 this is a simple provider.
/// In Phase 2 we’ll turn this into a StateNotifier/AsyncNotifier
/// that checks stored JWT and calls backend.
final authStatusProvider = StateProvider<AuthStatus>((ref) {
  // For now, always unauthenticated (will change in Phase 2)
  return AuthStatus.unauthenticated;
});
