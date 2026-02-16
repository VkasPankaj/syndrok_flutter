// lib/features/breath/presentation/breath_screen.dart
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/theme/context_x.dart';

import 'breath_controller.dart';
import 'breath_providers.dart';
import 'widgets/breathing_blob_painter.dart';

class BreathScreen extends ConsumerStatefulWidget {
  const BreathScreen({super.key});

  @override
  ConsumerState<BreathScreen> createState() => _BreathScreenState();
}

class _BreathScreenState extends ConsumerState<BreathScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animation;

  final AudioPlayer _player = AudioPlayer();

  bool _isMuted = false;
  bool _isPaused = false;
  String _selectedSound = 'Summer Rain';

  static const Map<String, String> _soundAssets = {
    'Summer Rain': 'sounds/rain.mp3',
    'Ocean Tide': 'sounds/rain.mp3',
    'Deep Forest': 'sounds/forest.mp3',
    'Soft Piano': 'sounds/soft_piano.mp3',
  };

  @override
  void initState() {
    super.initState();

    _animation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
      lowerBound: 0.0,
      upperBound: 1.0,
    );

    _player.setReleaseMode(ReleaseMode.loop);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(breathControllerProvider.notifier).start();
      _playSelectedSound();
    });
  }

  @override
  void dispose() {
    _animation.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(breathControllerProvider);

    if (!_isPaused) {
      _syncAnimation(state.phase);
    }

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: context.textSecondary),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          'Breathing',
          style: context.titleMd,
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() => _isMuted = !_isMuted);
              _player.setVolume(_isMuted ? 0.0 : 1.0);
            },
            icon: Icon(
              _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: context.textSecondary,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.spaceLg),
              child: Column(
                children: [
                  SizedBox(height: context.spaceXl),

                  // ─── HEADER ───────────────────────────
                  Text(
                    _labelForPhase(state.phase),
                    style: context.display.copyWith(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),

                  SizedBox(height: context.spaceSm),

                  Text(
                    _subtitleForPhase(state.phase).toUpperCase(),
                    textAlign: TextAlign.center,
                    style: context.captionStrong.copyWith(
                      color: context.muted,
                      letterSpacing: 1.8,
                    ),
                  ),

                  SizedBox(height: context.spaceXl),

                  // ─── BLOB WITH PLAY/PAUSE ─────────────
                  AnimatedBuilder(
                    animation: _animation,
                    builder: (_, __) {
                      final double size =
    math.min(MediaQuery.of(context).size.width * 0.75, 320.0).toDouble();


                      return SizedBox(
                        width: size,
                        height: size,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              painter: BreathingBlobPainter(
                                progress: _animation.value,
                                primaryColor: context.primary,
                                backgroundColor: context.bg,
                              ),
                              size: Size(size, size),
                            ),

                            // Play/Pause button
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                color: context.surface,
                                shape: BoxShape.circle,
                                boxShadow: [context.shadowMedium],
                                border: Border.all(
                                  color: context.divider.withOpacity(0.6),
                                  width: 1,
                                ),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: _togglePause,
                                  child: Icon(
                                    _isPaused
                                        ? Icons.play_arrow_rounded
                                        : Icons.pause_rounded,
                                    color: context.text,
                                    size: 34,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  SizedBox(height: context.spaceXl),

                  // ─── TIMER ────────────────────────────
                  Text(
                    state.remaining.toString().padLeft(2, '0'),
                    style: context.display.copyWith(
                      fontSize: 64,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),

                  const Spacer(),

                  // ─── ATMOSPHERE LABEL ─────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'ATMOSPHERE',
                      style: context.captionStrong.copyWith(
                        color: context.muted,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),

                  SizedBox(height: context.spaceMd),

                  // ─── SOUND OPTIONS ────────────────────
                  SizedBox(
                    height: 140,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.zero,
                      children: [
                        _SoundCard(
                          label: 'Summer Rain',
                          icon: Icons.water_drop_outlined,
                          selected: _selectedSound == 'Summer Rain',
                          onTap: () => _changeSound('Summer Rain'),
                        ),
                        SizedBox(width: context.spaceMd),
                        _SoundCard(
                          label: 'Ocean Tide',
                          icon: Icons.waves_outlined,
                          selected: _selectedSound == 'Ocean Tide',
                          onTap: () => _changeSound('Ocean Tide'),
                        ),
                        SizedBox(width: context.spaceMd),
                        _SoundCard(
                          label: 'Deep Forest',
                          icon: Icons.nature_outlined,
                          selected: _selectedSound == 'Deep Forest',
                          onTap: () => _changeSound('Deep Forest'),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: context.spaceXl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });

    if (_isPaused) {
      _animation.stop();
      _player.pause();
      ref.read(breathControllerProvider.notifier).pause();
    } else {
      ref.read(breathControllerProvider.notifier).resume();
      final state = ref.read(breathControllerProvider);
      _syncAnimation(state.phase);
      _player.resume();
    }
  }

  void _syncAnimation(BreathPhase phase) {
    if (phase == BreathPhase.inhale) {
      _animation.forward();
    } else if (phase == BreathPhase.exhale) {
      _animation.reverse();
    }
  }

  void _changeSound(String newSound) {
    setState(() => _selectedSound = newSound);
    _playSelectedSound();
  }

  void _playSelectedSound() async {
    final assetPath = _soundAssets[_selectedSound];

    if (assetPath != null) {
      try {
        await _player.stop();
        await _player.play(AssetSource(assetPath));
        await _player.setVolume(_isMuted ? 0.0 : 1.0);

        if (_isPaused) {
          await _player.pause();
        }
      } catch (e) {
        debugPrint('Audio file not found: $assetPath - Error: $e');
      }
    }
  }

  String _labelForPhase(BreathPhase phase) {
    switch (phase) {
      case BreathPhase.inhale:
        return 'Breathe In';
      case BreathPhase.idle:
        return 'Hold';
      case BreathPhase.exhale:
        return 'Breathe Out';
    }
  }

  String _subtitleForPhase(BreathPhase phase) {
    switch (phase) {
      case BreathPhase.inhale:
        return 'Allow the air to fill your lungs';
      case BreathPhase.idle:
        return 'Hold gently';
      case BreathPhase.exhale:
        return 'Release the air slowly';
    }
  }
}

// ──────────────────────────────────────────────
// Sound Card Widget
// ──────────────────────────────────────────────

class _SoundCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SoundCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 140,
        decoration: BoxDecoration(
          color: selected ? context.primary : context.surface,
          borderRadius: BorderRadius.circular(context.radiusLg),
          border: Border.all(
            color: selected
                ? context.primary.withOpacity(0.6)
                : context.divider.withOpacity(0.8),
            width: 1.2,
          ),
          boxShadow: selected ? [context.shadowMedium] : [context.shadowLow],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : context.muted,
              size: 38,
            ),
            SizedBox(height: context.spaceSm),

            Text(
              'SOUND',
              style: context.captionStrong.copyWith(
                color: selected ? Colors.white70 : context.muted,
                letterSpacing: 1.2,
              ),
            ),

            SizedBox(height: context.spaceXs),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.spaceSm),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.bodySm.copyWith(
                  color: selected ? Colors.white : context.text,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
