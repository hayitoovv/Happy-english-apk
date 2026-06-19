import 'dart:math';
import 'package:flutter/material.dart';

class FloatingEmoji extends StatefulWidget {
  const FloatingEmoji({
    super.key,
    required this.emoji,
    this.size = 56,
    this.amplitude = 6,
    this.duration = const Duration(milliseconds: 2200),
    this.phase = 0,
  });

  final String emoji;
  final double size;
  final double amplitude;
  final Duration duration;

  /// 0..1 — offset into the cycle so multiple emojis don't move in lock-step
  final double phase;

  @override
  State<FloatingEmoji> createState() => _FloatingEmojiState();
}

class _FloatingEmojiState extends State<FloatingEmoji>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: widget.duration,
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
        final t = (_c.value + widget.phase) % 1.0;
        final dy = sin(t * 2 * pi) * widget.amplitude;
        final rot = sin(t * 2 * pi) * 0.05;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: rot,
            child: Text(
              widget.emoji,
              style: TextStyle(fontSize: widget.size),
            ),
          ),
        );
      },
    );
  }
}
