import 'package:dio/dio.dart';
import 'package:syndrok/core/error/error_mapper.dart';

class OnboardingRepository {
  OnboardingRepository(this._dio);
  final Dio _dio;

  Future<void> submitOnboarding({
    required int age,
    required String gender,
    required int heightCm,
    required int weightKg,
    required String primaryGoal,
  }) async {
    try {
      await _dio.patch(
        '/profile/onboarding',
        data: {
          'age': age,
          'gender': gender,
          'heightCm': heightCm,
          'weightKg': weightKg,
          'primaryGoal': primaryGoal,
          'onboardingCompleted': true,
          'onboardingVersion': 1,
          'onboardingStep': 5,
        },
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }
  Future<bool> needsOnboarding() async {
  try {
    final res = await _dio.get('/profile/onboarding/status');
    return (res.data['needsOnboarding'] as bool?) ?? true;
  } on DioException catch (e) {
    throw ErrorMapper.fromDio(e);
  }
}

}
