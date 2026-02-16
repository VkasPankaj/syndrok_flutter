import 'package:dio/dio.dart';
import 'package:syndrok/core/error/error_mapper.dart';
import 'package:syndrok/features/profile/user_profile.dart';
import 'package:syndrok/features/settings/data/app_feedback.dart';

class ProfileRepository {
  ProfileRepository(this._dio);
  final Dio _dio;

  Future<UserProfile> getProfile() async {
    try {
      final response = await _dio.get('/profile');
      return UserProfile.fromJson(response.data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<UserProfile> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('/profile', data: data);
      return UserProfile.fromJson(response.data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<void> deleteAllData() async {
    try {
      await _dio.delete(
        '/data/delete-my-data',
        queryParameters: const {
          'confirmation': 'PERMANENTLY_DELETE_ALL_MY_DATA',
        },
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<void> sendAppFeedback(AppFeedbackRequest req) async {
    try {
      await _dio.post(
        '/feedback',
        data: req.toJson(),
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }
}
