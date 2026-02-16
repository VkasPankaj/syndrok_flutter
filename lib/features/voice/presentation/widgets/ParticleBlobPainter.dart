import 'dart:math';
import 'package:flutter/material.dart';
import 'package:syndrok/core/theme/context_x.dart';

/// ------------------------------------------------------------
///      THEME-AWARE PERPLEXITY-STYLE SPHERE BLOB
/// ------------------------------------------------------------

class Interactive3DSphereBlob extends StatefulWidget {
  final bool isSpeaking;
  final bool isRecording;

  const Interactive3DSphereBlob({
    super.key,
    required this.isSpeaking,
    required this.isRecording,
  });

  @override
  State<Interactive3DSphereBlob> createState() =>
      _Interactive3DSphereBlobState();
}

class _Interactive3DSphereBlobState extends State<Interactive3DSphereBlob>
    with TickerProviderStateMixin {
  late final AnimationController _rotationController;
  late final AnimationController _pulseController;

  Offset? _touch;

  bool get _active => widget.isSpeaking || widget.isRecording;

  @override
  void initState() {
    super.initState();

    _rotationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 30))
          ..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    if (_active) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant Interactive3DSphereBlob old) {
    final wasActive = old.isSpeaking || old.isRecording;

    if (_active && !wasActive) {
      _pulseController.repeat(reverse: true);
    } else if (!_active && wasActive) {
      _pulseController.stop();
      _pulseController.animateTo(0);
    }

    super.didUpdateWidget(old);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 🎨 THEME COLORS (resolved ONCE per frame)
    final baseColor = context.text;
    final activeColor = context.blobActive;
    final glowColor = context.primary.withOpacity(0.6);

    return GestureDetector(
      onPanDown: (d) => setState(() => _touch = d.localPosition),
      onPanUpdate: (d) => setState(() => _touch = d.localPosition),
      onPanEnd: (_) => setState(() => _touch = null),
      onPanCancel: () => setState(() => _touch = null),
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _rotationController,
          _pulseController,
        ]),
        builder: (_, __) {
          return CustomPaint(
            size: Size.infinite,
            painter: _SpherePainter(
              rotation: _rotationController.value,
              pulse: _buildPulseValue(),
              touch: _touch,
              active: _active,
              baseColor: baseColor,
              activeColor: activeColor,
              glowColor: glowColor,
            ),
          );
        },
      ),
    );
  }

  double _buildPulseValue() {
    if (!_active) {
      return 1.0 + (_pulseController.value * 0.05);
    }
    return 1.0 + (_pulseController.value * 0.22);
  }
}

/// ------------------------------------------------------------
///                    PAINTER
/// ------------------------------------------------------------
class _SpherePainter extends CustomPainter {
  final double rotation;
  final double pulse;
  final Offset? touch;
  final bool active;

  final Color baseColor;
  final Color activeColor;
  final Color glowColor;

  _SpherePainter({
    required this.rotation,
    required this.pulse,
    required this.touch,
    required this.active,
    required this.baseColor,
    required this.activeColor,
    required this.glowColor,
  });

  static const int count = 480;
  static const double radius = 120;

  static bool _init = false;
  static final List<Offset> _orig = [];
  static final List<Offset> _cur = [];

  final Paint dot = Paint()..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    if (!_init) _initPoints(center);

    for (int i = 0; i < count; i++) {
      Offset orig = _orig[i];
      Offset cur = _cur[i];

      Offset p = center + (orig - center) * pulse;

      // Touch repulsion
      if (touch != null) {
        final dist = (p - touch!).distance;
        if (dist < 80) {
          final force = (1 / max(dist, 18)) * 1000;
          p += (p - touch!).normalize() * force;
        }
      } else {
        p = Offset.lerp(cur, p, 0.1)!;
      }

      _cur[i] = p;

      // Depth
      final local = p - center;
      final depth = (local.distance / radius).clamp(0.0, 1.0);

      final dotSize = 0.8 + depth * 1.4;

      // 🎨 THEME-AWARE COLOR
      final color = Color.lerp(
        baseColor.withOpacity(0.9),
        activeColor,
        active ? depth : 0,
      )!
          .withOpacity(0.35 + depth * 0.65);

      dot.color = color;

      canvas.drawCircle(p, dotSize, dot);
    }
  }

  void _initPoints(Offset center) {
    _init = true;
    _orig.clear();
    _cur.clear();

    for (int i = 0; i < count; i++) {
      final t = i / count;
      final phi = acos(1 - 2 * t);
      final theta = pi * (3 - sqrt(5)) * i;

      final x = radius * sin(phi) * cos(theta);
      final y = radius * sin(phi) * sin(theta);

      final p = Offset(center.dx + x, center.dy + y);
      _orig.add(p);
      _cur.add(p);
    }
  }

  @override
  bool shouldRepaint(covariant _SpherePainter old) => true;
}

/// ------------------------------------------------------------
///                HELPERS
/// ------------------------------------------------------------
extension Normalize on Offset {
  Offset normalize() => distance == 0 ? this : this / distance;
}
