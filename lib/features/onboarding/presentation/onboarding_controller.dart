import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/features/onboarding/presentation/onboarding_providers.dart';

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, AsyncValue<void>>(
  OnboardingController.new,
);

class OnboardingController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncData(null);
  }

  Future<void> submit({
    required int age,
    required String gender,
    required int heightCm,
    required int weightKg,
    required String primaryGoal,
  }) async {
    state = const AsyncLoading();
    try {
      final repo = ref.read(onboardingRepositoryProvider);

      await repo.submitOnboarding(
        age: age,
        gender: gender,
        heightCm: heightCm,
        weightKg: weightKg,
        primaryGoal: primaryGoal,
      );
ref.invalidate(needsOnboardingProvider);

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
