import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/features/auth/presentation/auth_session.dart';
import 'package:syndrok/features/chat/presentation/chat_controller.dart';
import 'package:syndrok/features/chat/presentation/chat_providers.dart';
import 'package:syndrok/features/mood/presentation/providers/mood_providers.dart';
import 'package:syndrok/features/profile/presentation/profile_controller.dart';
import 'package:syndrok/features/settings/data/app_feedback.dart';
import '../../core/storage/token_storage.dart';
import '../../features/auth/presentation/auth_providers.dart';

final darkModeProvider = NotifierProvider<DarkModeNotifier, bool>(() {
  return DarkModeNotifier();
});

final languageProvider = NotifierProvider<LanguageNotifier, String>(() {
  return LanguageNotifier();
});

class DarkModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() {
    state = !state;
  }

  void setValue(bool value) {
    state = value;
  }
}

class LanguageNotifier extends Notifier<String> {
  @override
  String build() => "en";

  void setLanguage(String language) {
    state = language;
  }
}

final settingsControllerProvider = Provider((ref) {
  return SettingsController(ref);
});
final deleteMyDataProvider = Provider((ref) {
  return DeleteDataController(ref);
});

class SettingsController {
  final Ref ref;

  SettingsController(this.ref);

  Future<void> logout() async {
  await TokenStorage.clearTokens();
  AuthSession.clear();
  // 🔥 RESET ALL USER DATA
  ref.invalidate(profileProvider);
  ref.invalidate(moodControllerProvider);
  ref.invalidate(threadsProvider);
  ref.invalidate(chatControllerProvider);

  // Auth state last
  ref.read(authStatusProvider.notifier).logout();
}

  
}
class DeleteDataController {
  final Ref ref;
  DeleteDataController(this.ref);

  Future<void> deleteMyData() async {
    final repo = ref.read(profileRepositoryProvider);

     await repo.deleteAllData();
    

    // Clear local session
    await TokenStorage.clearTokens();
    AuthSession.clear();

    // Invalidate all user-scoped state
    ref.invalidate(profileProvider);
    ref.invalidate(moodControllerProvider);
    ref.invalidate(threadsProvider);
    ref.invalidate(chatControllerProvider);

    // Logout LAST
    ref.read(authStatusProvider.notifier).logout();
  }
}
  

final appFeedbackProvider = Provider((ref) {
  return AppFeedbackController(ref);
});

class AppFeedbackController {
  final Ref ref;
  AppFeedbackController(this.ref);

  Future<void> send(AppFeedbackRequest req) async {
        await ref.read(profileRepositoryProvider).sendAppFeedback(req);
  }
}
