import 'dart:math';
import 'package:flutter/material.dart';

/// Short celebratory burst of stars/hearts animated from center outwards.
/// Usage: push into an Overlay or Stack, then call .show().
class CelebrationBurst extends StatefulWidget {
  const CelebrationBurst({
    super.key,
    required this.trigger,
    this.particles = const ['⭐', '✨', '💫', '🎉', '❤️'],
  });

  /// Increment this integer to trigger a new burst.
  final int trigger;
  final List<String> particles;

  @override
  State<CelebrationBurst> createState() => _CelebrationBurstState();
}

class _CelebrationBurstState extends State<CelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  final _rng = Random();
  List<_Particle> _parts = [];

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didUpdateWidget(covariant CelebrationBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) {
      _spawn();
    }
  }

  void _spawn() {
    _parts = List.generate(14, (_) {
      final angle = _rng.nextDouble() * 2 * pi;
      final distance = 80 + _rng.nextDouble() * 120;
      return _Particle(
        emoji: widget.particles[_rng.nextInt(widget.particles.length)],
        dx: cos(angle) * distance,
        dy: sin(angle) * distance,
        rot: (_rng.nextDouble() - 0.5) * 2,
        size: 20 + _rng.nextDouble() * 16,
      );
    });
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          if (_c.value == 0 || _parts.isEmpty) return const SizedBox.shrink();
          return Stack(
            alignment: Alignment.center,
            children: _parts.map((p) {
              final t = Curves.easeOut.transform(_c.value);
              return Transform.translate(
                offset: Offset(p.dx * t, p.dy * t),
                child: Transform.rotate(
                  angle: p.rot * t * 2 * pi,
                  child: Opacity(
                    opacity: 1 - t,
                    child: Text(
                      p.emoji,
                      style: TextStyle(fontSize: p.size),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _Particle {
  _Particle({
    required this.emoji,
    required this.dx,
    required this.dy,
    required this.rot,
    required this.size,
  });
  final String emoji;
  final double dx;
  final double dy;
  final double rot;
  final double size;
}
