import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/network/dio_provider.dart';
import 'package:syndrok/features/profile/user_profile.dart';
import '../../../data/repositories/profile_repository.dart';

final profileRepositoryProvider =
    Provider<ProfileRepository>((ref) {final dio = ref.read(dioProvider);
  return ProfileRepository(dio);});

final profileProvider =
    AsyncNotifierProvider<ProfileController, UserProfile>(
  ProfileController.new,
);

class ProfileController extends AsyncNotifier<UserProfile> {
  ProfileRepository get _repo =>
      ref.read(profileRepositoryProvider);

  @override
  Future<UserProfile> build() async {
    return _repo.getProfile();
  }

  Future<void> refreshProfile() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.getProfile());
  }

  Future<void> updateProfile(UserProfile modified) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repo.updateProfile(modified.toJson()),
    );
  }
}
