import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final bool showGrid;
  final bool showParticles;

  const AnimatedBackground({
    super.key,
    required this.child,
    this.showGrid = true,
    this.showParticles = true,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF060912),
                  Color(0xFF080f1f),
                  Color(0xFF060912),
                ],
              ),
            ),
          ),
        ),
        if (widget.showParticles)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, _) => CustomPaint(
                painter: _GlowPainter(_controller.value),
              ),
            ),
          ),
        if (widget.showGrid)
          Positioned.fill(
            child: CustomPaint(painter: _GridPainter()),
          ),
        widget.child,
      ],
    );
  }
}

class _GlowPainter extends CustomPainter {
  final double progress;
  _GlowPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = (sin(progress * 2 * pi) + 1) / 2;

    final paint1 = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTheme.accent.withValues(alpha: 0.08 + pulse * 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.2, size.height * 0.2),
        radius: size.width * 0.6,
      ));
    canvas.drawCircle(
      Offset(size.width * 0.2, size.height * 0.2),
      size.width * 0.6,
      paint1,
    );

    final paint2 = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTheme.success.withValues(alpha: 0.04 + pulse * 0.02),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.8, size.height * 0.7),
        radius: size.width * 0.5,
      ));
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.7),
      size.width * 0.5,
      paint2,
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.progress != progress;
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.accent.withValues(alpha: 0.04)
      ..strokeWidth = 0.5;

    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}
