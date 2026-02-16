import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/network/dio_provider.dart';
import 'package:syndrok/data/repositories/voice_repository.dart';
import 'domain/voice_session.dart';

final voiceRepositoryProvider = Provider((ref) {
  final dio = ref.read(dioProvider);
  return VoiceRepository(dio);
});

final voiceSessionProvider = Provider((ref) => VoiceSession());
