import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/network/dio_provider.dart';
import 'package:syndrok/features/onboarding/data/onboarding_repository.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return OnboardingRepository(dio);
});

final needsOnboardingProvider = FutureProvider<bool>((ref) async {
  final repo = ref.watch(onboardingRepositoryProvider);
  return repo.needsOnboarding();
});