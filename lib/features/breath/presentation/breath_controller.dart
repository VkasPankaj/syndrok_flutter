import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum BreathPhase { inhale, exhale, idle }

class BreathState {
  final BreathPhase phase;
  final int remaining;
  final bool active;

  const BreathState({
    required this.phase,
    required this.remaining,
    required this.active,
  });

  factory BreathState.idle() =>
      const BreathState(phase: BreathPhase.idle, remaining: 0, active: false);

  BreathState copyWith({
    BreathPhase? phase,
    int? remaining,
    bool? active,
  }) {
    return BreathState(
      phase: phase ?? this.phase,
      remaining: remaining ?? this.remaining,
      active: active ?? this.active,
    );
  }
}

class BreathController extends Notifier<BreathState> {
  static const int inhaleSeconds = 5;
  static const int exhaleSeconds = 5;

  Timer? _timer;
  bool _isPaused = false;

  @override
  BreathState build() {
    return BreathState.idle();
  }

  void start() {
    _isPaused = false;
    _startPhase(BreathPhase.inhale, inhaleSeconds);
  }

  void stop() {
    _timer?.cancel();
    _isPaused = false;
    state = BreathState.idle();
  }

  void pause() {
    _isPaused = true;
    _timer?.cancel();
  }

  void resume() {
    if (!_isPaused || !state.active) return;
    
    _isPaused = false;
    // Resume with current phase and remaining time
    _startPhase(state.phase, state.remaining);
  }

  void _startPhase(BreathPhase phase, int seconds) {
    _timer?.cancel();

    state = BreathState(
      phase: phase,
      remaining: seconds,
      active: true,
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // Stop timer if paused
      if (_isPaused) {
        timer.cancel();
        return;
      }

      if (state.remaining <= 1) {
        timer.cancel();

        if (phase == BreathPhase.inhale) {
          _startPhase(BreathPhase.exhale, exhaleSeconds);
        } else {
          _startPhase(BreathPhase.inhale, inhaleSeconds);
        }
      } else {
        state = BreathState(
          phase: phase,
          remaining: state.remaining - 1,
          active: true,
        );
      }
    });
  }

  void dispose() {
    _timer?.cancel();
  }
}