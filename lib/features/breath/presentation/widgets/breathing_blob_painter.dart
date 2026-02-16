// lib/features/breath/presentation/widgets/breathing_blob_painter.dart
import 'package:flutter/material.dart';
import 'dart:math' as math;

class BreathingBlobPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final Color primaryColor;
  final Color backgroundColor;

  BreathingBlobPainter({
    required this.progress,
    required this.primaryColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2;

    // Number of concentric circles
    const circleCount = 4;

    // Draw from outermost to innermost
    for (int i = circleCount - 1; i >= 0; i--) {
      final baseRadius = maxRadius * (i + 1) / circleCount;
      
      // Animate radius based on progress
      // Each circle animates with a slight delay (ripple effect)
      final delay = i * 0.1;
      final animProgress = ((progress - delay).clamp(0.0, 1.0));
      
      // Scale factor: breathe in = expand, breathe out = contract
      final scale = 0.7 + (animProgress * 0.3);
      final radius = baseRadius * scale;

      // Calculate opacity - outer circles are more transparent
      final baseOpacity = 0.15 + (i * 0.15);
      final opacity = baseOpacity * (0.5 + animProgress * 0.5);

      // Draw the circle
      final paint = Paint()
        ..color = primaryColor.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, radius, paint);

      // Optional: Add a subtle border to each circle
      if (i < circleCount - 1) {
        final borderPaint = Paint()
          ..color = primaryColor.withOpacity(opacity * 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        
        canvas.drawCircle(center, radius, borderPaint);
      }
    }

    // Draw center circle (innermost, most opaque)
    final centerPaint = Paint()
      ..color = primaryColor.withOpacity(0.8 + progress * 0.2)
      ..style = PaintingStyle.fill;
    
    final centerScale = 0.8 + (progress * 0.2);
    final centerRadius = maxRadius * 0.2 * centerScale;
    canvas.drawCircle(center, centerRadius, centerPaint);

    // Add subtle glow effect in center
    final glowPaint = Paint()
      ..color = primaryColor.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    
    canvas.drawCircle(center, centerRadius * 1.2, glowPaint);
  }

  @override
  bool shouldRepaint(BreathingBlobPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}