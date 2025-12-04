import 'package:dio/dio.dart';
import 'package:syndrok/features/profile/user_profile.dart';
import 'package:syndrok/features/settings/data/app_feedback.dart';
import '../../core/network/dio_client.dart';

class ProfileRepository {
  final Dio _dio = DioClient.dio;

  Future<UserProfile> getProfile() async {
    final response = await _dio.get('/profile');
    return UserProfile.fromJson(response.data);
  }

  Future<UserProfile> updateProfile(Map<String, dynamic> data) async {
    final response = await _dio.patch('/profile', data: data);
    return UserProfile.fromJson(response.data);
  }
  Future<bool> deleteAllData() async {
  try {
    await _dio.delete(
      '/data/delete-my-data',
      queryParameters: {
        "confirmation": "PERMANENTLY_DELETE_ALL_MY_DATA"
      },
    );
    return true;
  } catch (e) {
    print("DELETE ALL DATA ERROR: $e");
    return false;
  }
}
Future<bool> sendAppFeedback(AppFeedbackRequest req) async {
  try {
    await _dio.post("/feedback", data: req.toJson());
    return true;
  } catch (e) {
    print("APP FEEDBACK ERROR: $e");
    return false;
  }
}


}
