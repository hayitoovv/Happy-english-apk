import 'package:flutter/material.dart';

import 'center_ornament.dart';
import 'hero_painters.dart';

/// Hero section: 3-column row with Boy + Center Ornament + Girl,
/// on a blue gradient with a subtle geometric Uzbek pattern.
class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onStartTap});
  final VoidCallback onStartTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            HeroColors.flagDark,
            HeroColors.flagMid,
            HeroColors.flagBlue,
          ],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: _PatternBackground(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
            child: Column(
              children: [
                const _TopBar(),
                const SizedBox(height: 4),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: const [
                      Expanded(
                        flex: 3,
                        child: Center(child: BoyCharacter()),
                      ),
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2),
                          child: Center(child: CenterOrnament()),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Center(child: GirlCharacter()),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _Slogans(),
                const SizedBox(height: 12),
                _CTAButton(onTap: onStartTap),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🎓',
                    style: TextStyle(fontSize: 16, color: Colors.white)),
                SizedBox(width: 6),
                Text(
                  'Happy English',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🇺🇿', style: TextStyle(fontSize: 16)),
                SizedBox(width: 6),
                Text(
                  'O\'zbekiston',
                  style: TextStyle(
                    color: HeroColors.flagDark,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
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

class _Slogans extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Bilim oling. Amaliyoting. Yuksaling!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.92),
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Learn. Practice. Succeed.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 12,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

class _CTAButton extends StatefulWidget {
  const _CTAButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_CTAButton> createState() => _CTAButtonState();
}

class _CTAButtonState extends State<_CTAButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _c.forward(),
      onTapCancel: () => _c.reverse(),
      onTapUp: (_) {
        _c.reverse();
        widget.onTap();
      },
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final scale = 1 - _c.value * 0.05;
          return Transform.scale(scale: scale, child: child);
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                HeroColors.gold,
                Color(0xFFE8C14D),
                HeroColors.gold,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: HeroColors.gold.withValues(alpha: 0.55),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'BOSHLASH',
                style: TextStyle(
                  color: HeroColors.flagDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.5,
                ),
              ),
              SizedBox(width: 10),
              Icon(
                Icons.arrow_forward_rounded,
                color: HeroColors.flagDark,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtle Uzbek geometric tile pattern as a background, very low alpha.
class _PatternBackground extends StatelessWidget {
  const _PatternBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PatternPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _PatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    const step = 32.0;
    for (double x = 0; x < size.width + step; x += step) {
      for (double y = 0; y < size.height + step; y += step) {
        final center = Offset(x, y);
        // Small 4-pointed rhombus as tile
        final path = Path()
          ..moveTo(center.dx, center.dy - 6)
          ..lineTo(center.dx + 6, center.dy)
          ..lineTo(center.dx, center.dy + 6)
          ..lineTo(center.dx - 6, center.dy)
          ..close();
        canvas.drawPath(path, paint);
        // Cross in middle
        canvas.drawLine(Offset(center.dx - 3, center.dy),
            Offset(center.dx + 3, center.dy), paint);
        canvas.drawLine(Offset(center.dx, center.dy - 3),
            Offset(center.dx, center.dy + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter old) => false;
}
