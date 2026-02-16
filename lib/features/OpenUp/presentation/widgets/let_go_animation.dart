import 'package:flutter/material.dart';
import 'dart:math' as math;

class LetGoAnimation extends StatefulWidget {
  final String text;
  final VoidCallback onFinished;

  const LetGoAnimation({
    super.key,
    required this.text,
    required this.onFinished,
  });

  @override
  State<LetGoAnimation> createState() => _LetGoAnimationState();
}

class _LetGoAnimationState extends State<LetGoAnimation>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _sparkController;
  late AnimationController _glowController;
  
  late Animation<double> _textFadeAnimation;
  late Animation<double> _burnAnimation;
  late Animation<double> _sparkRiseAnimation;
  late Animation<double> _messageAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    // Main animation controller (7 seconds total)
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7000),
    );

    // Spark particles animation
    _sparkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    // Glow pulsing animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    // Text fades out (0.3 to 0.5)
    _textFadeAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.3, 0.5, curve: Curves.easeIn),
    );

    // Burning effect (0.25 to 0.6)
    _burnAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.25, 0.6, curve: Curves.easeOut),
    );

    // Sparks rising (0.4 to 1.0)
    _sparkRiseAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );

    // Message appears (0.5 to 0.7)
    _messageAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.5, 0.7, curve: Curves.easeOut),
    );

    // Glow appears at bottom (0.3 to 0.8)
    _glowAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.3, 0.8, curve: Curves.easeInOut),
    );

    _mainController.forward();

    // Call onFinished after animation completes
    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 1000), widget.onFinished);
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _sparkController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0A0E1A),
            Color(0xFF141414),
            Color(0xFF1A1410),
          ],
          stops: [0.0, 0.6, 1.0],
        ),
      ),
      child: AnimatedBuilder(
        animation: Listenable.merge([_mainController, _sparkController, _glowController]),
        builder: (context, child) {
          final screenHeight = MediaQuery.of(context).size.height;
          final screenWidth = MediaQuery.of(context).size.width;
          
          return Stack(
            children: [
              // Bottom glow
              if (_glowAnimation.value > 0)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildBottomGlow(),
                ),

              // Text in center (fades as it burns)
              if (_burnAnimation.value < 0.95)
                Positioned(
                  top: screenHeight * 0.35,
                  left: 0,
                  right: 0,
                  child: _buildBurningText(),
                ),

              // Floating sparks
              if (_sparkRiseAnimation.value > 0)
                ..._buildFloatingSparks(screenWidth, screenHeight),

              // Message
              if (_messageAnimation.value > 0)
                Positioned(
                  top: screenHeight * 0.45,
                  left: 32,
                  right: 32,
                  child: _buildMessage(),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBurningText() {
    final fadeProgress = _textFadeAnimation.value;
    final burnProgress = _burnAnimation.value;
    
    // Text is fully visible at start, then fades out as it burns
    final opacity = (1.0 - fadeProgress - burnProgress * 0.5).clamp(0.0, 1.0);
    
    return Center(
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: 320,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Stack(
            children: [
              // The text
              Text(
                widget.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _getTextColor(burnProgress),
                  fontSize: 16,
                  height: 1.6,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.3,
                ),
              ),
              
              // Burn effect overlay
              if (burnProgress > 0.1)
                Positioned.fill(
                  child: CustomPaint(
                    painter: TextBurnPainter(burnProgress),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomGlow() {
    final glowIntensity = _glowAnimation.value;
    final pulse = _glowController.value;
    
    return Container(
      height: 400,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.bottomCenter,
          radius: 1.2,
          colors: [
            Color.lerp(
              Colors.orange.withOpacity(0),
              Colors.orange.withOpacity(0.4 + pulse * 0.15),
              glowIntensity,
            )!,
            Color.lerp(
              Colors.deepOrange.withOpacity(0),
              Colors.deepOrange.withOpacity(0.3 + pulse * 0.1),
              glowIntensity,
            )!,
            Colors.transparent,
          ],
          stops: const [0.0, 0.4, 1.0],
        ),
      ),
    );
  }

  List<Widget> _buildFloatingSparks(double screenWidth, double screenHeight) {
    final random = math.Random(54321);
    final sparkIntensity = _sparkRiseAnimation.value;
    
    return List.generate(12, (index) {
      // Each spark has its own timing
      final sparkDelay = index * 0.08;
      final sparkProgress = ((_sparkController.value + sparkDelay) % 1.0);
      
      // Sparks start from bottom center area and float upward
      final startX = screenWidth / 2 + (random.nextDouble() - 0.5) * 100;
      final drift = (random.nextDouble() - 0.5) * 80 * sparkProgress;
      
      final x = startX + drift;
      final y = screenHeight - 100 - (sparkProgress * screenHeight * 0.85);
      
      // Fade in and out
      final opacity = (
        math.sin(sparkProgress * math.pi) * 
        sparkIntensity * 
        (0.6 + random.nextDouble() * 0.4)
      ).clamp(0.0, 1.0);
      
      final size = 3.0 + random.nextDouble() * 4;
      final isLargeSpark = random.nextDouble() > 0.7;
      
      return Positioned(
        left: x - size / 2,
        top: y,
        child: Opacity(
          opacity: opacity,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isLargeSpark ? Colors.orange : Colors.deepOrange.shade300,
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.6),
                  blurRadius: isLargeSpark ? 15 : 8,
                  spreadRadius: isLargeSpark ? 3 : 1,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildMessage() {
    final messageProgress = _messageAnimation.value;
    final opacity = (messageProgress * 1.5).clamp(0.0, 1.0);
    
    return Opacity(
      opacity: opacity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Your burden has been\nreleased.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              height: 1.3,
              fontWeight: FontWeight.w300,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Take a deep breath.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Color _getTextColor(double burnProgress) {
    if (burnProgress < 0.3) {
      return Color.lerp(
        Colors.white.withOpacity(0.9),
        Colors.white.withOpacity(0.7),
        burnProgress / 0.3,
      )!;
    } else {
      return Color.lerp(
        Colors.white.withOpacity(0.7),
        Colors.orange.withOpacity(0.3),
        (burnProgress - 0.3) / 0.7,
      )!;
    }
  }
}

// Custom painter for text burn effect
class TextBurnPainter extends CustomPainter {
  final double progress;

  TextBurnPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress < 0.1) return;

    final paint = Paint()
      ..style = PaintingStyle.fill;

    final random = math.Random(42);
    
    // Create glowing burn particles on the text
    final particleCount = (progress * 25).round();
    
    for (int i = 0; i < particleCount; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = (random.nextDouble() * 2 + 1) * progress;

      // Glowing orange particles
      paint.color = Color.lerp(
        Colors.orange,
        Colors.deepOrange,
        random.nextDouble(),
      )!.withOpacity((progress * 0.6).clamp(0.0, 0.7));

      canvas.drawCircle(Offset(x, y), radius, paint);
    }

    // Add some brighter spots
    for (int i = 0; i < particleCount ~/ 3; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5;

      paint.color = Colors.yellow.withOpacity((progress * 0.4).clamp(0.0, 0.5));
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(TextBurnPainter oldDelegate) => progress != oldDelegate.progress;
}