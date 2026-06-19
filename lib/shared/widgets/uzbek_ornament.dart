import 'dart:math';
import 'package:flutter/material.dart';

/// Uzbek/Central-Asian inspired color palette used across the app's
/// national-themed UI (welcome screen, ornamental borders).
class UzbekPalette {
  static const flagBlue = Color(0xFF0099CC);
  static const deepBlue = Color(0xFF004E89);
  static const skyBlue = Color(0xFFB9E2F5);
  static const emerald = Color(0xFF00A651);
  static const gold = Color(0xFFFFC107);
  static const terracotta = Color(0xFFC1440E);
  static const cream = Color(0xFFFFF9E6);
  static const ivory = Color(0xFFFFF5D6);
}

/// An 8-pointed Islamic/Uzbek star inside a circle — classic suzani/
/// madrasa motif. Can be used standalone or as an ornament inside a
/// larger decorative composition.
class UzbekStar extends StatelessWidget {
  const UzbekStar({
    super.key,
    this.size = 64,
    this.color = UzbekPalette.flagBlue,
    this.innerColor,
    this.strokeWidth = 2.5,
    this.filled = true,
  });

  final double size;
  final Color color;
  final Color? innerColor;
  final double strokeWidth;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _UzbekStarPainter(
        color: color,
        innerColor: innerColor ?? color.withValues(alpha: 0.2),
        strokeWidth: strokeWidth,
        filled: filled,
      ),
    );
  }
}

class _UzbekStarPainter extends CustomPainter {
  _UzbekStarPainter({
    required this.color,
    required this.innerColor,
    required this.strokeWidth,
    required this.filled,
  });

  final Color color;
  final Color innerColor;
  final double strokeWidth;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    // Two overlapping squares rotated 45° form an 8-pointed star.
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = -pi / 2 + i * (pi / 4);
      final isOuter = i.isEven;
      final radius = isOuter ? r : r * 0.55;
      final x = center.dx + cos(angle) * radius;
      final y = center.dy + sin(angle) * radius;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    if (filled) {
      final fillPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            innerColor,
            color,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawPath(path, fillPaint);
    }

    final strokePaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);

    // Inner small star dot
    final innerDotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, r * 0.12, innerDotPaint);
  }

  @override
  bool shouldRepaint(covariant _UzbekStarPainter o) =>
      o.color != color || o.innerColor != innerColor || o.filled != filled;
}

/// Decorative rosette ring with small dots — simple suzani-style bordering.
/// Good for framing a medallion or a title card.
class UzbekBorderFrame extends StatelessWidget {
  const UzbekBorderFrame({
    super.key,
    required this.child,
    this.color = UzbekPalette.flagBlue,
    this.thickness = 6,
    this.dotCount = 24,
    this.radius = 22,
  });

  final Widget child;
  final Color color;
  final double thickness;
  final int dotCount;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _BorderFramePainter(
        color: color,
        thickness: thickness,
        dotCount: dotCount,
        radius: radius,
      ),
      child: Padding(
        padding: EdgeInsets.all(thickness + 6),
        child: child,
      ),
    );
  }
}

class _BorderFramePainter extends CustomPainter {
  _BorderFramePainter({
    required this.color,
    required this.thickness,
    required this.dotCount,
    required this.radius,
  });
  final Color color;
  final double thickness;
  final int dotCount;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(thickness / 2),
      Radius.circular(radius),
    );

    // Outer rounded rect border
    final border = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(rrect, border);

    // Inner dashed-looking border via small dots
    final inner = rect.deflate(thickness + 6);
    final dotPaint = Paint()..color = color.withValues(alpha: 0.7);

    // Distribute dots along the perimeter of inner rounded rect.
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(inner, Radius.circular(radius - 4)));
    final metrics = path.computeMetrics().toList();
    final totalLen = metrics.fold<double>(0, (a, m) => a + m.length);
    final step = totalLen / dotCount;

    for (var m in metrics) {
      double d = 0;
      while (d < m.length) {
        final pos = m.getTangentForOffset(d);
        if (pos != null) {
          canvas.drawCircle(pos.position, 2.2, dotPaint);
        }
        d += step;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BorderFramePainter o) =>
      o.color != color ||
      o.thickness != thickness ||
      o.dotCount != dotCount ||
      o.radius != radius;
}

/// Horizontal 3-color stripe mimicking the Uzbekistan flag.
class UzbekFlagStripe extends StatelessWidget {
  const UzbekFlagStripe({super.key, this.height = 4});
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            child: Container(color: UzbekPalette.flagBlue),
          ),
          Expanded(child: Container(color: Colors.white)),
          Expanded(child: Container(color: UzbekPalette.emerald)),
        ],
      ),
    );
  }
}

/// Circular medallion frame for an avatar/emoji — inspired by traditional
/// ceramic tile art. Use as a decorative wrapper around an emoji.
class UzbekMedallion extends StatelessWidget {
  const UzbekMedallion({
    super.key,
    required this.child,
    this.size = 140,
    this.primary = UzbekPalette.flagBlue,
    this.accent = UzbekPalette.gold,
  });

  final Widget child;
  final double size;
  final Color primary;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring (suzani-style decorative)
          CustomPaint(
            size: Size.square(size),
            painter: _MedallionOuterPainter(
              primary: primary,
              accent: accent,
            ),
          ),
          // Inner cream circle holding the content
          Container(
            width: size * 0.7,
            height: size * 0.7,
            decoration: BoxDecoration(
              color: UzbekPalette.cream,
              shape: BoxShape.circle,
              border: Border.all(color: accent, width: 2),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ],
      ),
    );
  }
}

class _MedallionOuterPainter extends CustomPainter {
  _MedallionOuterPainter({required this.primary, required this.accent});
  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2;
    final innerR = outerR * 0.72;

    // Outer filled ring
    final ringPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          primary,
          Color.lerp(primary, Colors.white, 0.35) ?? primary,
          primary,
          Color.lerp(primary, Colors.black, 0.2) ?? primary,
          primary,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerR));
    canvas.drawCircle(center, outerR, ringPaint);

    // 12 decorative petals between outer and inner edges
    final petalPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 12; i++) {
      final angle = i * (2 * pi / 12);
      final r = (outerR + innerR) / 2;
      final x = center.dx + cos(angle) * r;
      final y = center.dy + sin(angle) * r;
      canvas.drawCircle(Offset(x, y), 4, petalPaint);
    }

    // Accent thin outer line
    final linePaint = Paint()
      ..color = accent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, outerR - 1, linePaint);
    canvas.drawCircle(center, innerR + 2, linePaint);
  }

  @override
  bool shouldRepaint(covariant _MedallionOuterPainter o) =>
      o.primary != primary || o.accent != accent;
}
