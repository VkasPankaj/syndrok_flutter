import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/network/dio_provider.dart';
import 'package:syndrok/data/repositories/mood_repository.dart';
import 'package:syndrok/features/mood/data/mood_entry.dart';
import '../mood_controller.dart';

final moodRepositoryProvider = Provider<MoodRepository>(
  (ref){final dio = ref.read(dioProvider);
  return MoodRepository(dio);},
);
final moodControllerProvider =
    AsyncNotifierProvider.autoDispose<MoodController, List<MoodEntry>>(
  MoodController.new,
);

