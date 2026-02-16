import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:vibration/vibration.dart';

/// =====================
/// STATE
/// =====================

enum RecordingStatus {
  idle,
  recording,
  recorded,
  playing,
  paused,
}

class VentState {
  final String text;
  final RecordingStatus recordingStatus;
  final bool released;
  final String? audioPath;
  final Duration recordingDuration;
  final Duration playbackPosition;
  final Duration? audioDuration;

  const VentState({
    this.text = '',
    this.recordingStatus = RecordingStatus.idle,
    this.released = false,
    this.audioPath,
    this.recordingDuration = Duration.zero,
    this.playbackPosition = Duration.zero,
    this.audioDuration,
  });

  bool get hasContent => text.isNotEmpty || audioPath != null;
  bool get isRecording => recordingStatus == RecordingStatus.recording;
  bool get isPlaying => recordingStatus == RecordingStatus.playing;
  bool get isPaused => recordingStatus == RecordingStatus.paused;

  bool get hasRecording =>
      audioPath != null &&
      recordingStatus != RecordingStatus.idle &&
      recordingStatus != RecordingStatus.recording;

  VentState copyWith({
    String? text,
    RecordingStatus? recordingStatus,
    bool? released,
    String? audioPath,
    bool clearAudioPath = false,
    Duration? recordingDuration,
    Duration? playbackPosition,
    Duration? audioDuration,
    bool clearAudioDuration = false,
  }) {
    return VentState(
      text: text ?? this.text,
      recordingStatus: recordingStatus ?? this.recordingStatus,
      released: released ?? this.released,
      audioPath: clearAudioPath ? null : (audioPath ?? this.audioPath),
      recordingDuration: recordingDuration ?? this.recordingDuration,
      playbackPosition: playbackPosition ?? this.playbackPosition,
      audioDuration:
          clearAudioDuration ? null : (audioDuration ?? this.audioDuration),
    );
  }
}

/// =====================
/// PROVIDER
/// =====================

final ventControllerProvider =
    NotifierProvider.autoDispose<VentController, VentState>(
  VentController.new,
);

/// =====================
/// CONTROLLER
/// =====================

class VentController extends Notifier<VentState> {
  late AudioRecorder _recorder;
  late AudioPlayer _player;

  Timer? _recordingTimer;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<PlayerState>? _playerStateSub;

  bool _isDisposed = false;
  String? _currentAudioPath;

  @override
  VentState build() {
    _recorder = AudioRecorder();
    _player = AudioPlayer();
      _setupPlaybackListeners(); 
    ref.onDispose(() {
      _isDisposed = true;
      _cleanup(); // fire-and-forget
    });

    return const VentState();
  }

  /// =====================
  /// TEXT
  /// =====================

  void updateText(String value) {
    if (_isDisposed) return;
    state = state.copyWith(text: value);
  }

  /// =====================
  /// RECORDING
  /// =====================

  Future<bool> startRecording() async {
    if (_isDisposed) return false;

    try {
      if (await _recorder.isRecording()) {
        await _recorder.stop();
      }

      await _recorder.dispose();
      _recorder = AudioRecorder();
      await Future.delayed(const Duration(milliseconds: 300));

      if (!await _recorder.hasPermission()) return false;

      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/vent_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 44100,
          bitRate: 128000,
          numChannels: 1,
        ),
        path: path,
      );

      if (_isDisposed) return false;

      _currentAudioPath = path;

      state = state.copyWith(
        recordingStatus: RecordingStatus.recording,
        audioPath: path,
        recordingDuration: Duration.zero,
      );

      _startRecordingTimer();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stopRecording() async {
    if (_isDisposed || !state.isRecording) return;

    _recordingTimer?.cancel();

    try {
      final path = await _recorder.stop();
      if (_isDisposed || path == null) return;

      final file = File(path);
      if (!file.existsSync() || file.lengthSync() < 1000) {
        _deleteFile(path);
        if (!_isDisposed) {
          state = state.copyWith(
            recordingStatus: RecordingStatus.idle,
            clearAudioPath: true,
          );
        }
        return;
      }

      if (_isDisposed) return;

      state = state.copyWith(recordingStatus: RecordingStatus.recorded);
      await _loadAudioDuration(path);
    } catch (_) {}
  }

  Future<void> cancelRecording() async {
    if (_isDisposed) return;

    _recordingTimer?.cancel();

    try {
      if (await _recorder.isRecording()) {
        await _recorder.stop();
      }
    } catch (_) {}

    try {
      await _player.stop();
    } catch (_) {}

    final path = _currentAudioPath;
    _currentAudioPath = null;

    if (!_isDisposed) {
      state = state.copyWith(
        recordingStatus: RecordingStatus.idle,
        clearAudioPath: true,
        recordingDuration: Duration.zero,
        playbackPosition: Duration.zero,
        clearAudioDuration: true,
      );
    }

    if (path != null) _deleteFile(path);
  }

  /// =====================
  /// PLAYBACK
  /// =====================

  Future<void> togglePlayback() async {
  if (_isDisposed || state.audioPath == null) return;

  try {
    if (_player.playing) {
      await _player.pause();
      return;
    }

    if (_player.processingState == ProcessingState.idle ||
        _player.processingState == ProcessingState.completed) {
      await _player.setFilePath(state.audioPath!);
    }

    await _player.play();
  } catch (e) {
    print('❌ togglePlayback error: $e');
  }
}



  Future<void> seekTo(Duration position) async {
    if (_isDisposed || state.audioPath == null) return;

    try {
      await _player.seek(position);

      if (_isDisposed) return;

      state = state.copyWith(playbackPosition: position);
    } catch (_) {}
  }

  Future<void> stopPlayback() async {
    if (_isDisposed) return;

    try {
      await _player.stop();
    } catch (_) {}

    if (!_isDisposed) {
      state = state.copyWith(
        recordingStatus: RecordingStatus.recorded,
        playbackPosition: Duration.zero,
      );
    }
  }

  /// =====================
  /// LET IT GO
  /// =====================

  Future<void> letItGo() async {
    if (_isDisposed) return;

    if (await Vibration.hasVibrator()) {
      Vibration.vibrate(duration: 30, amplitude: 40);
    }

    try {
      await _player.stop();
    } catch (_) {}

    if (!_isDisposed) {
      state = const VentState(released: true);
    }
  }

  /// =====================
  /// BOTTOM SHEET / NAV
  /// =====================

  void onRecordingSheetClosed() {
    if (_isDisposed) return;
    if (state.isRecording) {
      stopRecording();
    }
  }

  void prepareForExit() {
    if (_isDisposed) return;
    _recordingTimer?.cancel();
  }

  /// =====================
  /// INTERNAL HELPERS
  /// =====================

  void _startRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer =
        Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isDisposed || !state.isRecording) return;
      state =
          state.copyWith(recordingDuration: Duration(seconds: timer.tick));
    });
  }

  Future<void> _loadAudioDuration(String path) async {
    try {
      await _player.setFilePath(path);
      await Future.delayed(const Duration(milliseconds: 100));

      if (_isDisposed) return;

      final duration = _player.duration;
      if (duration != null) {
        state = state.copyWith(audioDuration: duration);
      }
    } catch (_) {}
  }

  void _setupPlaybackListeners() {
  _positionSub?.cancel();
  _playerStateSub?.cancel();

  _positionSub = _player.positionStream.listen((pos) {
    if (_isDisposed) return;
    state = state.copyWith(playbackPosition: pos);
  });

  _playerStateSub = _player.playerStateStream.listen((playerState) {
    if (_isDisposed) return;

    final playing = playerState.playing;
    final processing = playerState.processingState;

    if (processing == ProcessingState.completed) {
      state = state.copyWith(
        recordingStatus: RecordingStatus.recorded,
        playbackPosition: Duration.zero,
      );
      _player.seek(Duration.zero);
      return;
    }

    if (playing) {
      state = state.copyWith(recordingStatus: RecordingStatus.playing);
    } else if (!playing &&
        processing != ProcessingState.loading &&
        processing != ProcessingState.buffering) {
      state = state.copyWith(recordingStatus: RecordingStatus.paused);
    }
  });
}



  Future<void> _cleanup() async {
    final path = _currentAudioPath;

    _recordingTimer?.cancel();
    _positionSub?.cancel();
    _playerStateSub?.cancel();

    try {
      await _recorder.dispose();
      await _player.dispose();
    } catch (_) {}

    if (path != null) _deleteFile(path);
  }

  void _deleteFile(String path) {
    try {
      final file = File(path);
      if (file.existsSync()) {
        file.deleteSync();
      }
    } catch (_) {}
  }
}
