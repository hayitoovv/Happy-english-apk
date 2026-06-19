import 'package:flutter/material.dart';
import 'hero_painters.dart';

class CenterOrnament extends StatefulWidget {
  const CenterOrnament({super.key});

  @override
  State<CenterOrnament> createState() => _CenterOrnamentState();
}

class _CenterOrnamentState extends State<CenterOrnament>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rot;

  @override
  void initState() {
    super.initState();
    _rot = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _rot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _rotatingStar(size: 40),
            const DashedVerticalLine(height: 14),
            _FrameCard(),
            const DashedVerticalLine(height: 14),
            _rotatingStar(size: 40, mirror: true),
          ],
        );
      },
    );
  }

  Widget _rotatingStar({required double size, bool mirror = false}) {
    return AnimatedBuilder(
      animation: _rot,
      builder: (_, _) {
        final angle = _rot.value * 2 * 3.14159;
        return Transform.rotate(
          angle: mirror ? -angle : angle,
          child: CustomPaint(
            size: Size.square(size),
            painter: UzbekStarPainter(),
          ),
        );
      },
    );
  }
}

class _FrameCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: HeroColors.frameCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: HeroColors.gold, width: 3),
        boxShadow: [
          BoxShadow(
            color: HeroColors.gold.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 4 corner dots
          const Positioned(left: 2, top: 2, child: _CornerDot()),
          const Positioned(right: 2, top: 2, child: _CornerDot()),
          const Positioned(left: 2, bottom: 2, child: _CornerDot()),
          const Positioned(right: 2, bottom: 2, child: _CornerDot()),
          // Inner thin border
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: HeroColors.gold.withValues(alpha: 0.6),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '4-SINFLAR UCHUN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: HeroColors.flagDark,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 1),
                const Text(
                  'MAXSUS\nPLATFORMA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    color: HeroColors.flagDark,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 1.2,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        HeroColors.gold,
                        HeroColors.dressRed,
                        HeroColors.gold,
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Bilim oling. Amaliyoting.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 8.5,
                    color: Color(0xFF555555),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  'Yuksaling!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: HeroColors.flagBlue,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Learn. Practice. Succeed!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 8,
                    color: Color(0xFF888888),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CornerDot extends StatelessWidget {
  const _CornerDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: HeroColors.gold,
        shape: BoxShape.circle,
      ),
    );
  }
}
