import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/data/repositories/voice_repository.dart';
import 'domain/voice_session.dart';

final voiceRepositoryProvider = Provider((ref) {
  return VoiceRepository();
});

final voiceSessionProvider = Provider((ref) => VoiceSession());
