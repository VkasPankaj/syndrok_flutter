import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:syndrok/features/profile/user_profile.dart';
import '../../../data/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider((ref) => ProfileRepository());

final profileProvider =
    StateNotifierProvider<ProfileController, AsyncValue<UserProfile>>(
        (ref) => ProfileController(ref));

class ProfileController extends StateNotifier<AsyncValue<UserProfile>> {
  final Ref ref;

  ProfileController(this.ref) : super(const AsyncLoading()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final repo = ref.read(profileRepositoryProvider);
      final profile = await repo.getProfile();
      state = AsyncValue.data(profile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateProfile(UserProfile modified) async {
    try {
      state = const AsyncLoading();

      final repo = ref.read(profileRepositoryProvider);
      final updated = await repo.updateProfile(modified.toJson());

      state = AsyncValue.data(updated);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
