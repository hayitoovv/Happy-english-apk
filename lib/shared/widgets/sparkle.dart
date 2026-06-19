import 'package:flutter/material.dart';

/// Small pulsing star/sparkle decoration for cards.
class Sparkle extends StatefulWidget {
  const Sparkle({
    super.key,
    this.size = 14,
    this.color = Colors.white,
    this.phase = 0,
  });

  final double size;
  final Color color;
  final double phase;

  @override
  State<Sparkle> createState() => _SparkleState();
}

class _SparkleState extends State<Sparkle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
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
        final t = ((_c.value + widget.phase) % 1.0).clamp(0.0, 1.0);
        final scale = 0.7 + t * 0.5;
        final opacity = 0.4 + t * 0.6;
        return Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: Icon(
              Icons.auto_awesome,
              size: widget.size,
              color: widget.color,
            ),
          ),
        );
      },
    );
  }
}
