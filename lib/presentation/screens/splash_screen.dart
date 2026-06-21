import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/app_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final isLoggedIn = await auth.isLoggedIn();
    if (!mounted) return;
    await Navigator.pushReplacementNamed(
      context,
      isLoggedIn ? '/main' : '/login',
    );
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (_, _) => CustomPaint(
                painter: _SplashBgPainter(_bgController.value),
              ),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _GridPainter())),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _BookIcon()
                    .animate()
                    .scale(
                      begin: const Offset(0.1, 0.1),
                      end: const Offset(1, 1),
                      duration: 900.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 600.ms),
                const SizedBox(height: 36),
                GlowText(
                  t('appName'),
                  glowColor: AppTheme.accent,
                  style: GoogleFonts.rajdhani(
                    color: AppTheme.accent,
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 3,
                  ),
                ).animate().fadeIn(delay: 400.ms, duration: 800.ms),
                const SizedBox(height: 10),
                Text(
                  t('appSubtitle'),
                  style: GoogleFonts.inter(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    letterSpacing: 0.5,
                  ),
                ).animate().fadeIn(delay: 700.ms, duration: 600.ms),
                const SizedBox(height: 64),
                const SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    color: AppTheme.accent,
                    strokeWidth: 1.5,
                  ),
                ).animate().fadeIn(delay: 1200.ms, duration: 500.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.accent.withValues(alpha: 0.1),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accent.withValues(alpha: 0.2),
            blurRadius: 30,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(
        Icons.school_rounded,
        color: AppTheme.accent,
        size: 52,
      ),
    );
  }
}

class _SplashBgPainter extends CustomPainter {
  final double progress;
  _SplashBgPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = (sin(progress * 2 * pi) + 1) / 2;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTheme.accent.withValues(alpha: 0.10 + pulse * 0.05),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: size.center(Offset.zero), radius: size.width * 0.7),
      );
    canvas.drawCircle(size.center(Offset.zero), size.width * 0.7, paint);
  }

  @override
  bool shouldRepaint(_SplashBgPainter old) => old.progress != progress;
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.accent.withValues(alpha: 0.04)
      ..strokeWidth = 0.5;
    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}
