import 'dart:math';
import 'package:flutter/material.dart';

class BreathingCurvePainter extends CustomPainter {
  final double progress;

  BreathingCurvePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final midY = size.height / 2;
    final amplitude = 40 * progress;
    final waveLength = size.width;

    path.moveTo(0, midY);

    for (double x = 0; x <= size.width; x += 10) {
      final y = midY +
          sin((x / waveLength) * 2 * pi) * amplitude;
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant BreathingCurvePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
