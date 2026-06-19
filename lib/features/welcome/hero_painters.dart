import 'dart:math' as math;
import 'package:flutter/material.dart';

class HeroColors {
  static const flagBlue = Color(0xFF1565C0);
  static const flagMid = Color(0xFF1A4A8A);
  static const flagDark = Color(0xFF0D3B6E);
  static const gold = Color(0xFFD4A017);
  static const skin = Color(0xFFF5CBA7);
  static const brown = Color(0xFF2C1810);
  static const capDeep = Color(0xFF1A237E);
  static const bookGreen = Color(0xFF2E7D32);
  static const dressRed = Color(0xFFC62828);
  static const patternYellow = Color(0xFFF5C842);
  static const patternGreen = Color(0xFF2E7D32);
  static const patternPurple = Color(0xFF9C27B0);
  static const duppiPink = Color(0xFF880E4F);
  static const frameCream = Color(0xFFFFF8E1);
  static const bookBlue = Color(0xFF1565C0);
}

/// Uzbek boy in a chapan + doppi, holding a green book ("BILIM KELAJAK KALITI").
class BoyCharacter extends StatelessWidget {
  const BoyCharacter({super.key, this.size = const Size(120, 200)});
  final Size size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: size, painter: _BoyPainter());
  }
}

class _BoyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Legs
    fill.color = HeroColors.flagDark;
    _roundRect(canvas, fill,
        Rect.fromLTWH(w * 0.38, h * 0.72, w * 0.1, h * 0.23), 4);
    _roundRect(canvas, fill,
        Rect.fromLTWH(w * 0.52, h * 0.72, w * 0.1, h * 0.23), 4);

    // Body / chapan (long coat)
    final bodyRect = Rect.fromLTWH(w * 0.24, h * 0.38, w * 0.52, h * 0.42);
    fill.color = HeroColors.flagBlue;
    _roundRect(canvas, fill, bodyRect, 10);

    // Chapan inner V-shape accent
    stroke
      ..color = HeroColors.gold
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(w * 0.26, h * 0.39),
      Offset(w * 0.5, h * 0.52),
      stroke,
    );
    canvas.drawLine(
      Offset(w * 0.74, h * 0.39),
      Offset(w * 0.5, h * 0.52),
      stroke,
    );
    // Gold center stripe
    stroke.strokeWidth = 2.5;
    canvas.drawLine(
      Offset(w * 0.5, h * 0.52),
      Offset(w * 0.5, h * 0.79),
      stroke,
    );

    // Raised left arm (waving)
    stroke
      ..color = HeroColors.flagBlue
      ..strokeWidth = w * 0.115;
    canvas.drawLine(
      Offset(w * 0.26, h * 0.44),
      Offset(w * 0.08, h * 0.22),
      stroke,
    );
    // Hand (skin circle) at tip of waving hand
    fill.color = HeroColors.skin;
    canvas.drawCircle(Offset(w * 0.08, h * 0.2), w * 0.06, fill);

    // Right arm down (holding book along body)
    stroke
      ..color = HeroColors.flagBlue
      ..strokeWidth = w * 0.115;
    canvas.drawLine(
      Offset(w * 0.74, h * 0.44),
      Offset(w * 0.78, h * 0.66),
      stroke,
    );

    // Book in right hand (held slightly forward of body)
    final bookRect = Rect.fromLTWH(w * 0.6, h * 0.58, w * 0.32, h * 0.2);
    fill.color = HeroColors.bookGreen;
    _roundRect(canvas, fill, bookRect, 2);
    // Book spine line
    stroke
      ..color = HeroColors.gold
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(bookRect.left + 2, bookRect.top + 2),
      Offset(bookRect.left + 2, bookRect.bottom - 2),
      stroke,
    );
    // Book text (3 lines)
    _drawTextCentered(canvas,
        text: 'BILIM',
        center: bookRect.center.translate(0, -bookRect.height * 0.28),
        fontSize: 7,
        color: Colors.white,
        bold: true);
    _drawTextCentered(canvas,
        text: 'KELAJAK',
        center: bookRect.center.translate(0, -bookRect.height * 0.05),
        fontSize: 7,
        color: HeroColors.gold,
        bold: true);
    _drawTextCentered(canvas,
        text: 'KALITI',
        center: bookRect.center.translate(0, bookRect.height * 0.2),
        fontSize: 7,
        color: Colors.white,
        bold: true);

    // Head
    final headCenter = Offset(w * 0.5, h * 0.22);
    final headR = w * 0.14;
    fill.color = HeroColors.skin;
    canvas.drawCircle(headCenter, headR, fill);

    // Hair showing under doppi (small arc behind ears)
    fill.color = HeroColors.brown;
    canvas.drawArc(
      Rect.fromCircle(center: headCenter, radius: headR),
      math.pi * 0.95,
      math.pi * 1.1,
      false,
      fill,
    );

    // Doppi (traditional cap)
    final doppiRect = Rect.fromLTWH(
      w * 0.3,
      h * 0.08,
      w * 0.4,
      h * 0.08,
    );
    fill.color = HeroColors.capDeep;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        doppiRect,
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
        bottomLeft: const Radius.circular(4),
        bottomRight: const Radius.circular(4),
      ),
      fill,
    );
    // Doppi gold trim (bottom edge)
    stroke
      ..color = HeroColors.gold
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(doppiRect.left, doppiRect.bottom),
      Offset(doppiRect.right, doppiRect.bottom),
      stroke,
    );
    // Doppi pattern (4 small gold dots)
    fill.color = HeroColors.gold;
    for (int i = 0; i < 4; i++) {
      final x = doppiRect.left + doppiRect.width * (0.2 + i * 0.2);
      canvas.drawCircle(Offset(x, doppiRect.top + doppiRect.height * 0.5), 2.2,
          fill);
    }

    // Face: eyes
    fill.color = HeroColors.brown;
    canvas.drawCircle(
        Offset(headCenter.dx - headR * 0.35, headCenter.dy - headR * 0.05),
        2.2,
        fill);
    canvas.drawCircle(
        Offset(headCenter.dx + headR * 0.35, headCenter.dy - headR * 0.05),
        2.2,
        fill);

    // Smile (arc)
    stroke
      ..color = HeroColors.brown
      ..strokeWidth = 1.8;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(headCenter.dx, headCenter.dy + headR * 0.35),
        radius: headR * 0.35,
      ),
      0,
      math.pi,
      false,
      stroke,
    );

    // Rosy cheeks
    fill.color = const Color(0x33E57373);
    canvas.drawCircle(
        Offset(headCenter.dx - headR * 0.55, headCenter.dy + headR * 0.25),
        3,
        fill);
    canvas.drawCircle(
        Offset(headCenter.dx + headR * 0.55, headCenter.dy + headR * 0.25),
        3,
        fill);
  }

  @override
  bool shouldRepaint(covariant _BoyPainter oldDelegate) => false;
}

/// Uzbek girl in an atlas dress + duppi with braids + earrings.
class GirlCharacter extends StatelessWidget {
  const GirlCharacter({super.key, this.size = const Size(120, 200)});
  final Size size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: size, painter: _GirlPainter());
  }
}

class _GirlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Legs
    fill.color = HeroColors.duppiPink;
    _roundRect(canvas, fill,
        Rect.fromLTWH(w * 0.4, h * 0.8, w * 0.08, h * 0.18), 4);
    _roundRect(canvas, fill,
        Rect.fromLTWH(w * 0.52, h * 0.8, w * 0.08, h * 0.18), 4);

    // Dress (flares out at bottom)
    final dressPath = Path()
      ..moveTo(w * 0.26, h * 0.42)
      ..lineTo(w * 0.74, h * 0.42)
      ..lineTo(w * 0.82, h * 0.82)
      ..lineTo(w * 0.18, h * 0.82)
      ..close();
    fill.color = HeroColors.dressRed;
    canvas.drawPath(dressPath, fill);

    // Atlas ikat pattern (horizontal colored stripes)
    final stripeColors = [
      HeroColors.patternYellow,
      HeroColors.patternGreen,
      HeroColors.patternPurple,
      HeroColors.gold,
    ];
    stroke.strokeWidth = 3;
    for (int i = 0; i < 4; i++) {
      stroke.color = stripeColors[i];
      final y = h * (0.5 + i * 0.06);
      final insetLeft = 0.26 + (i + 1) * 0.005;
      final insetRight = 0.74 - (i + 1) * 0.005;
      canvas.drawLine(
        Offset(w * insetLeft, y),
        Offset(w * insetRight, y),
        stroke,
      );
    }

    // Sleeves
    fill.color = HeroColors.dressRed;
    _roundRect(canvas, fill,
        Rect.fromLTWH(w * 0.12, h * 0.42, w * 0.15, h * 0.2), 6);
    _roundRect(canvas, fill,
        Rect.fromLTWH(w * 0.73, h * 0.42, w * 0.15, h * 0.2), 6);

    // Book held in front with both arms
    final bookRect = Rect.fromLTWH(w * 0.28, h * 0.55, w * 0.44, h * 0.2);
    fill.color = HeroColors.bookBlue;
    _roundRect(canvas, fill, bookRect, 2);
    stroke
      ..color = HeroColors.gold
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(bookRect.left + 2, bookRect.top + 2),
      Offset(bookRect.left + 2, bookRect.bottom - 2),
      stroke,
    );
    _drawTextCentered(canvas,
        text: 'ILM',
        center: bookRect.center.translate(0, -bookRect.height * 0.3),
        fontSize: 7,
        color: Colors.white,
        bold: true);
    _drawTextCentered(canvas,
        text: 'CHIROYLI',
        center: bookRect.center.translate(0, -bookRect.height * 0.05),
        fontSize: 7,
        color: HeroColors.gold,
        bold: true);
    _drawTextCentered(canvas,
        text: 'KELAJAK',
        center: bookRect.center.translate(0, bookRect.height * 0.22),
        fontSize: 7,
        color: Colors.white,
        bold: true);

    // Hands (skin circles at book corners)
    fill.color = HeroColors.skin;
    canvas.drawCircle(Offset(bookRect.left + 2, bookRect.center.dy),
        w * 0.055, fill);
    canvas.drawCircle(Offset(bookRect.right - 2, bookRect.center.dy),
        w * 0.055, fill);

    // Head
    final headCenter = Offset(w * 0.5, h * 0.22);
    final headR = w * 0.14;
    fill.color = HeroColors.skin;
    canvas.drawCircle(headCenter, headR, fill);

    // Braids (2 black paths from under duppi going down sides)
    stroke
      ..color = HeroColors.brown
      ..strokeWidth = 6;
    final leftBraidPath = Path()
      ..moveTo(w * 0.38, h * 0.28)
      ..cubicTo(
          w * 0.3, h * 0.35, w * 0.22, h * 0.45, w * 0.2, h * 0.53);
    canvas.drawPath(leftBraidPath, stroke);
    final rightBraidPath = Path()
      ..moveTo(w * 0.62, h * 0.28)
      ..cubicTo(
          w * 0.7, h * 0.35, w * 0.78, h * 0.45, w * 0.8, h * 0.53);
    canvas.drawPath(rightBraidPath, stroke);
    // Braid end gold buttons
    fill.color = HeroColors.gold;
    canvas.drawCircle(Offset(w * 0.2, h * 0.53), 3, fill);
    canvas.drawCircle(Offset(w * 0.8, h * 0.53), 3, fill);

    // Duppi (girl's cap — dark pink with decorations)
    final duppiRect = Rect.fromLTWH(w * 0.28, h * 0.07, w * 0.44, h * 0.1);
    fill.color = HeroColors.duppiPink;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        duppiRect,
        topLeft: const Radius.circular(10),
        topRight: const Radius.circular(10),
        bottomLeft: const Radius.circular(2),
        bottomRight: const Radius.circular(2),
      ),
      fill,
    );
    // Flower decorations on duppi
    fill.color = HeroColors.gold;
    canvas.drawCircle(
        Offset(duppiRect.left + duppiRect.width * 0.25, duppiRect.center.dy),
        3,
        fill);
    fill.color = HeroColors.patternGreen;
    canvas.drawCircle(
        Offset(duppiRect.left + duppiRect.width * 0.5, duppiRect.center.dy),
        3.5,
        fill);
    fill.color = HeroColors.dressRed;
    canvas.drawCircle(
        Offset(duppiRect.left + duppiRect.width * 0.75, duppiRect.center.dy),
        3,
        fill);

    // Earrings
    fill.color = HeroColors.gold;
    canvas.drawCircle(
        Offset(headCenter.dx - headR * 0.9, headCenter.dy + headR * 0.3),
        3,
        fill);
    canvas.drawCircle(
        Offset(headCenter.dx + headR * 0.9, headCenter.dy + headR * 0.3),
        3,
        fill);

    // Face: eyes
    fill.color = HeroColors.brown;
    canvas.drawCircle(
        Offset(headCenter.dx - headR * 0.35, headCenter.dy - headR * 0.05),
        2.2,
        fill);
    canvas.drawCircle(
        Offset(headCenter.dx + headR * 0.35, headCenter.dy - headR * 0.05),
        2.2,
        fill);

    // Smile
    stroke
      ..color = HeroColors.brown
      ..strokeWidth = 1.8;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(headCenter.dx, headCenter.dy + headR * 0.35),
        radius: headR * 0.35,
      ),
      0,
      math.pi,
      false,
      stroke,
    );

    // Rosy cheeks
    fill.color = const Color(0x33E57373);
    canvas.drawCircle(
        Offset(headCenter.dx - headR * 0.55, headCenter.dy + headR * 0.25),
        3,
        fill);
    canvas.drawCircle(
        Offset(headCenter.dx + headR * 0.55, headCenter.dy + headR * 0.25),
        3,
        fill);
  }

  @override
  bool shouldRepaint(covariant _GirlPainter oldDelegate) => false;
}

/// 8-pointed Islamic/Uzbek geometric star made of two overlapping squares
/// (Rub el Hizb style). Gold outline with blue fill inside.
class UzbekStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 2;

    // Two rotated squares = 8-point star
    final outerPath = Path();
    for (int i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * (math.pi / 4);
      final isOuter = i.isEven;
      final radius = isOuter ? r : r * 0.6;
      final x = center.dx + math.cos(angle) * radius;
      final y = center.dy + math.sin(angle) * radius;
      if (i == 0) {
        outerPath.moveTo(x, y);
      } else {
        outerPath.lineTo(x, y);
      }
    }
    outerPath.close();

    // Blue fill
    final fill = Paint()
      ..color = HeroColors.flagBlue
      ..style = PaintingStyle.fill;
    canvas.drawPath(outerPath, fill);

    // Gold outline
    final stroke = Paint()
      ..color = HeroColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(outerPath, stroke);

    // Inner square rotated 45
    final innerR = r * 0.3;
    final innerPath = Path();
    for (int i = 0; i < 4; i++) {
      final angle = -math.pi / 4 + i * (math.pi / 2);
      final x = center.dx + math.cos(angle) * innerR;
      final y = center.dy + math.sin(angle) * innerR;
      if (i == 0) {
        innerPath.moveTo(x, y);
      } else {
        innerPath.lineTo(x, y);
      }
    }
    innerPath.close();
    canvas.drawPath(
        innerPath,
        Paint()
          ..color = HeroColors.gold
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant UzbekStarPainter oldDelegate) => false;
}

/// Dashed vertical gold line between the star and the frame card.
class DashedVerticalLine extends StatelessWidget {
  const DashedVerticalLine({
    super.key,
    this.height = 18,
    this.color = HeroColors.gold,
    this.dashLength = 3,
    this.dashSpace = 3,
  });

  final double height;
  final Color color;
  final double dashLength;
  final double dashSpace;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(2, height),
      painter: _DashedLinePainter(
        color: color,
        dashLength: dashLength,
        dashSpace: dashSpace,
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({
    required this.color,
    required this.dashLength,
    required this.dashSpace,
  });
  final Color color;
  final double dashLength;
  final double dashSpace;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, (y + dashLength).clamp(0, size.height)),
        paint,
      );
      y += dashLength + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter old) => false;
}

// -- helpers --

void _roundRect(Canvas canvas, Paint paint, Rect rect, double radius) {
  canvas.drawRRect(
    RRect.fromRectAndRadius(rect, Radius.circular(radius)),
    paint,
  );
}

void _drawTextCentered(
  Canvas canvas, {
  required String text,
  required Offset center,
  required double fontSize,
  required Color color,
  bool bold = false,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        color: color,
        letterSpacing: 0.3,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(
    canvas,
    Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
  );
}
