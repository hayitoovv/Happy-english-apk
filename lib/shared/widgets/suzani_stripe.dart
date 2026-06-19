import 'package:flutter/material.dart';
import '../theme/edu_palette.dart';

/// Decorative ornamental stripe used at the top of the welcome screen and
/// as a section divider. Colored segments laid out horizontally.
class SuzaniStripe extends StatelessWidget {
  const SuzaniStripe({super.key, this.height = 14});
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, height),
            painter: _SuzaniPainter(),
          );
        },
      ),
    );
  }
}

class _SuzaniPainter extends CustomPainter {
  // Pattern: BlueDark 20, Gold 6, Red 10, Gold 6, Green 20, Gold 6, BlueDark 20
  static const _segments = <_Seg>[
    _Seg(20, EduPalette.blueDark),
    _Seg(6, EduPalette.gold),
    _Seg(10, EduPalette.cardRed),
    _Seg(6, EduPalette.gold),
    _Seg(20, EduPalette.cardGreen),
    _Seg(6, EduPalette.gold),
    _Seg(20, EduPalette.blueDark),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final totalUnit = _segments.fold<double>(0, (a, s) => a + s.w);
    double x = 0;
    while (x < size.width) {
      for (final seg in _segments) {
        final w = seg.w;
        final paint = Paint()..color = seg.color;
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
        x += w;
        if (x >= size.width) break;
      }
      // Prevent infinite loop when totalUnit==0
      if (totalUnit == 0) break;
    }
  }

  @override
  bool shouldRepaint(covariant _SuzaniPainter oldDelegate) => false;
}

class _Seg {
  const _Seg(this.w, this.color);
  final double w;
  final Color color;
}
