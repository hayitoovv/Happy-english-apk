import 'dart:math';
import 'package:flutter/material.dart';

/// Playful animated pastel background with floating blobs and sparkles.
/// Blobs are positioned to AVOID the top 20% (header area) so they don't
/// bleed into titles/score widgets.
class PlayfulBackground extends StatefulWidget {
  const PlayfulBackground({super.key, required this.child});
  final Widget child;

  @override
  State<PlayfulBackground> createState() => _PlayfulBackgroundState();
}

class _PlayfulBackgroundState extends State<PlayfulBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final List<_Blob> _blobs;
  late final List<_Dot> _dots;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    final rng = Random(42);
    _blobs = [
      _Blob(
        color: const Color(0xFFFFE082),
        size: 200,
        xRange: [0.02, 0.1],
        yRange: [0.45, 0.55],
        phase: rng.nextDouble(),
      ),
      _Blob(
        color: const Color(0xFFB2EBF2),
        size: 180,
        xRange: [0.8, 0.95],
        yRange: [0.35, 0.45],
        phase: rng.nextDouble(),
      ),
      _Blob(
        color: const Color(0xFFF8BBD0),
        size: 220,
        xRange: [0.75, 0.9],
        yRange: [0.75, 0.85],
        phase: rng.nextDouble(),
      ),
      _Blob(
        color: const Color(0xFFC5E1A5),
        size: 200,
        xRange: [0.05, 0.18],
        yRange: [0.82, 0.92],
        phase: rng.nextDouble(),
      ),
    ];

    _dots = List.generate(
      12,
      (i) => _Dot(
        x: rng.nextDouble(),
        y: 0.25 + rng.nextDouble() * 0.7,
        size: 3 + rng.nextDouble() * 5,
        color: [
          const Color(0xFFFFAB91),
          const Color(0xFF90CAF9),
          const Color(0xFFCE93D8),
          const Color(0xFFFFF59D),
        ][rng.nextInt(4)],
        phase: rng.nextDouble(),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFFDF5),
                Color(0xFFFFF9E6),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) => CustomPaint(
              painter: _BackgroundPainter(
                blobs: _blobs,
                dots: _dots,
                t: _c.value,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _Blob {
  _Blob({
    required this.color,
    required this.size,
    required this.xRange,
    required this.yRange,
    required this.phase,
  });

  final Color color;
  final double size;
  final List<double> xRange;
  final List<double> yRange;
  final double phase;
}

class _Dot {
  _Dot({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    required this.phase,
  });

  final double x;
  final double y;
  final double size;
  final Color color;
  final double phase;
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter({
    required this.blobs,
    required this.dots,
    required this.t,
  });

  final List<_Blob> blobs;
  final List<_Dot> dots;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in blobs) {
      final localT = (t + b.phase) % 1.0;
      final cycle = sin(localT * 2 * pi);
      final cx = size.width *
          (b.xRange[0] + (b.xRange[1] - b.xRange[0]) * ((cycle + 1) / 2));
      final cy = size.height *
          (b.yRange[0] + (b.yRange[1] - b.yRange[0]) * ((-cycle + 1) / 2));

      final paint = Paint()
        ..color = b.color.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 38);
      canvas.drawCircle(Offset(cx, cy), b.size / 2, paint);
    }

    for (final d in dots) {
      final localT = (t + d.phase) % 1.0;
      final opacity = 0.25 + ((sin(localT * 2 * pi) + 1) / 2) * 0.45;
      final paint = Paint()..color = d.color.withValues(alpha: opacity);
      canvas.drawCircle(
        Offset(size.width * d.x, size.height * d.y),
        d.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter oldDelegate) =>
      oldDelegate.t != t;
}
