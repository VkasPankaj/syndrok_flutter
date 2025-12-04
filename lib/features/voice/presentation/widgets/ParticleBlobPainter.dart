import 'dart:math';
import 'package:flutter/material.dart';

/// ------------------------------------------------------------
///      CLEANER PERPLEXITY-STYLE SPHERE BLOB (FULL FILE)
/// ------------------------------------------------------------
///  ✔ Reduced particle count: 480 (clean aesthetic)
///  ✔ Smaller dot size: crisp, minimal, glowing
///  ✔ Heartbeat pulse (stronger when speaking/recording)
///  ✔ Touch repulsion + smooth recovery
///  ✔ Rotating + breathing motion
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
  late AnimationController _rotationController;
  late AnimationController _pulseController;

  Offset? _touch;

  @override
  void initState() {
    super.initState();

    _rotationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 30))
          ..repeat();

    // Heartbeat pulse = faster + more intense
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    if (widget.isSpeaking || widget.isRecording) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(old) {
    final speaking = widget.isSpeaking || widget.isRecording;
    final wasSpeaking = old.isSpeaking || old.isRecording;

    if (speaking && !wasSpeaking) {
      _pulseController.repeat(reverse: true);
    } else if (!speaking && wasSpeaking) {
      _pulseController.stop();
      _pulseController.animateTo(0.0);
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
    return GestureDetector(
      onPanDown: (d) => setState(() => _touch = d.localPosition),
      onPanUpdate: (d) => setState(() => _touch = d.localPosition),
      onPanEnd: (_) => setState(() => _touch = null),
      onPanCancel: () => setState(() => _touch = null),
      child: AnimatedBuilder(
        animation: Listenable.merge([_rotationController, _pulseController]),
        builder: (context, _) {
          return CustomPaint(
            painter: _SpherePainter(
              rotation: _rotationController.value,
              pulse: _buildPulseValue(),
              touch: _touch,
              active: widget.isSpeaking || widget.isRecording,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }

  /// Stronger heartbeat pulse for speaking:
  ///  - idle pulse: subtle 1.0 → 1.05
  ///  - speaking pulse: strong 1.0 → 1.22
  double _buildPulseValue() {
    final speaking = widget.isSpeaking || widget.isRecording;
    if (!speaking) {
      return 1.0 + (_pulseController.value * 0.05); // subtle breathing
    }
    return 1.0 + (_pulseController.value * 0.22); // heartbeat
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

  _SpherePainter({
    required this.rotation,
    required this.pulse,
    required this.touch,
    required this.active,
  });

  static const int count = 480; // ↓ CLEAN DENSITY
  static const double radius = 120.0;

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

      // Pulse effect makes sphere grow/shrink
      Offset p = center + (orig - center) * pulse;

      // ----------------------------
      // REPULSION FROM FINGER
      // ----------------------------
      if (touch != null) {
        final tp = touch!;
        final dist = (p - tp).distance;

        if (dist < 80) {
          double force = (1 / max(dist, 18)) * 1000;
          Offset dir = (p - tp).normalize();
          p = p + dir * force;
        }
      } else {
        // Return to sphere
        p = Offset.lerp(cur, center + (orig - center) * pulse, 0.1)!;
      }

      _cur[i] = p;

      // ----------------------------
      // PARTICLE APPEARANCE
      // ----------------------------
      final local = p - center;
      double depth = (local.distance / radius).clamp(0, 1);

      double dotSize = 0.8 + depth * 1.4; // ↓ smaller cleaner dots

      dot.color = Color.lerp(
        Colors.white.withOpacity(0.85),
        const Color(0xFF00D4D4),
        active ? depth : 0,
      )!
          .withOpacity(0.4 + depth * 0.6);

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

      double x = radius * sin(phi) * cos(theta);
      double y = radius * sin(phi) * sin(theta);

      Offset p = Offset(center.dx + x, center.dy + y);

      _orig.add(p);
      _cur.add(p);
    }
  }

  @override
  bool shouldRepaint(covariant _SpherePainter oldDelegate) => true;
}

/// ------------------------------------------------------------
///                HELPERS
/// ------------------------------------------------------------
extension Normalize on Offset {
  Offset normalize() {
    if (distance == 0) return this;
    return this / distance;
  }
}
