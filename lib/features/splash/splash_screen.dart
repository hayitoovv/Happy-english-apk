import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../shared/theme/edu_palette.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fade;
  Timer? _advanceTimer;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _advanceTimer = Timer(const Duration(milliseconds: 3200), () {
      if (mounted) context.go('/intro');
    });
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF8E6), // light ivory
              Color(0xFFFFF3D1), // warm cream
              Color(0xFFFBE5B8), // soft honey
            ],
            stops: [0, 0.55, 1],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(child: _PaperGlow()),
              ),
              Center(
                child: FadeTransition(
                  opacity: _fade,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(flex: 2),
                      // Lottie book-loading centerpiece
                      SizedBox(
                        width: 260,
                        height: 260,
                        child: Lottie.asset(
                          'assets/lottie/loading.json',
                          fit: BoxFit.contain,
                          frameRate: FrameRate.max,
                          repeat: true,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Decorative ornate top flourish
                      const Text(
                        '❖ ✦ ❖',
                        style: TextStyle(
                          color: EduPalette.gold,
                          fontSize: 18,
                          letterSpacing: 12,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ShaderMask(
                        shaderCallback: (r) => const LinearGradient(
                          colors: [
                            EduPalette.blueDark,
                            Color(0xFF143B6E),
                            EduPalette.blueDark,
                          ],
                        ).createShader(r),
                        child: const Text(
                          'Happy English',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Gold accent divider
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _side(false),
                          Container(
                            margin:
                                const EdgeInsets.symmetric(horizontal: 10),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: EduPalette.gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                          _side(true),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Bilim — Kelajak Kaliti',
                        style: TextStyle(
                          color: const Color(0xFF8B5A2B), // warm brown
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.italic,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const Spacer(flex: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🇺🇿', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text(
                            'O\'zbekiston bolalari uchun',
                            style: TextStyle(
                              color: EduPalette.blueDark
                                  .withValues(alpha: 0.55),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _side(bool rightSide) {
    return Container(
      width: 60,
      height: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: rightSide ? Alignment.centerLeft : Alignment.centerRight,
          end: rightSide ? Alignment.centerRight : Alignment.centerLeft,
          colors: const [
            Colors.transparent,
            EduPalette.gold,
          ],
        ),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// Warm parchment-style glow behind the Lottie — soft pulsing warm circles.
class _PaperGlow extends StatefulWidget {
  const _PaperGlow();

  @override
  State<_PaperGlow> createState() => _PaperGlowState();
}

class _PaperGlowState extends State<_PaperGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        return CustomPaint(painter: _PaperGlowPainter(_c.value));
      },
    );
  }
}

class _PaperGlowPainter extends CustomPainter {
  _PaperGlowPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.38);
    final baseR = size.width * 0.55;

    final pulse = t * 2 * math.pi;

    // Inner warm gold glow
    final opacity1 = 0.12 + 0.08 * (0.5 + 0.5 * math.sin(pulse));
    final paint1 = Paint()
      ..color = EduPalette.gold.withValues(alpha: opacity1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 90);
    canvas.drawCircle(
      center,
      baseR * 0.6 + 18 * math.sin(pulse),
      paint1,
    );

    // Outer honey halo
    final opacity2 = 0.06 + 0.04 * (0.5 + 0.5 * math.sin(pulse + 1.5));
    final paint2 = Paint()
      ..color = const Color(0xFFD4A017).withValues(alpha: opacity2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 100);
    canvas.drawCircle(center, baseR, paint2);

    // Decorative scattered small dots (like sparkling book pages)
    final dotPaint = Paint()
      ..color = EduPalette.gold.withValues(
        alpha: 0.18 + 0.18 * (0.5 + 0.5 * math.sin(pulse + 0.7)),
      );
    final dots = <Offset>[
      Offset(size.width * 0.15, size.height * 0.18),
      Offset(size.width * 0.85, size.height * 0.22),
      Offset(size.width * 0.1, size.height * 0.55),
      Offset(size.width * 0.88, size.height * 0.6),
      Offset(size.width * 0.22, size.height * 0.75),
      Offset(size.width * 0.78, size.height * 0.8),
    ];
    for (final d in dots) {
      canvas.drawCircle(d, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PaperGlowPainter old) => old.t != t;
}
