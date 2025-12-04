import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:syndrok/features/profile/presentation/profile_controller.dart';
import 'package:syndrok/features/settings/data/app_feedback.dart';
import '../../core/storage/token_storage.dart';
import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/auth_state.dart';

final darkModeProvider = StateProvider<bool>((ref) => false);
final languageProvider = StateProvider<String>((ref) => "en");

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
    await TokenStorage.clearToken();
    ref.read(authStatusProvider.notifier).state = AuthStatus.unauthenticated;
  }
  
}
class DeleteDataController {
  final Ref ref;
  DeleteDataController(this.ref);

  Future<bool> deleteMyData() async {
    final repo = ref.read(profileRepositoryProvider);

    final ok = await repo.deleteAllData();

    if (ok) {
      // Clear token and logout
      await TokenStorage.clearToken();
      ref.read(authStatusProvider.notifier).state =
          AuthStatus.unauthenticated;
    }

    return ok;
  }
  
}

final appFeedbackProvider = Provider((ref) {
  return AppFeedbackController(ref);
});

class AppFeedbackController {
  final Ref ref;
  AppFeedbackController(this.ref);

  Future<bool> send(AppFeedbackRequest req) async {
    return await ref.read(profileRepositoryProvider).sendAppFeedback(req);
  }
}

