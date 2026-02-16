import 'package:dio/dio.dart';
import 'package:syndrok/core/error/error_mapper.dart';
import 'package:syndrok/features/mood/data/mood_entry.dart';

class MoodRepository {
  MoodRepository(this._dio);
  final Dio _dio;

  Future<void> saveMood(MoodEntry entry) async {
    try {
      await _dio.post(
        '/mood',
        data: {
          'mood': entry.mood,
          'note': entry.note,
          'linkedThreadId': entry.linkedThreadId,
        },
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }

  Future<List<MoodEntry>> fetchMoods() async {
    try {
      final res = await _dio.get('/mood');
      return (res.data as List)
          .map((e) => MoodEntry.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDio(e);
    }
  }
}
