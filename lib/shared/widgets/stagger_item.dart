import 'package:flutter/material.dart';

/// Fade + rise-in entrance animation with configurable delay (for staggering).
class StaggerItem extends StatefulWidget {
  const StaggerItem({
    super.key,
    required this.child,
    required this.index,
    this.delayPerIndex = const Duration(milliseconds: 80),
    this.duration = const Duration(milliseconds: 450),
  });

  final Widget child;
  final int index;
  final Duration delayPerIndex;
  final Duration duration;

  @override
  State<StaggerItem> createState() => _StaggerItemState();
}

class _StaggerItemState extends State<StaggerItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));

    Future.delayed(widget.delayPerIndex * widget.index, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
