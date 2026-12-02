import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A small coffee bean icon: a tilted oval with an S-shaped crease.
///
/// Material Icons has no coffee bean, so it is drawn here. [color] fills the
/// bean; [creaseColor] should match whatever the icon sits on.
class CoffeeBeanIcon extends StatelessWidget {
  const CoffeeBeanIcon({
    required this.color,
    required this.creaseColor,
    this.size = 18,
    super.key,
  });

  final Color color;
  final Color creaseColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: CoffeeBeanPainter(color: color, creaseColor: creaseColor),
    );
  }
}

/// Paints the bean for [CoffeeBeanIcon].
class CoffeeBeanPainter extends CustomPainter {
  const CoffeeBeanPainter({required this.color, required this.creaseColor});

  final Color color;
  final Color creaseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 4);

    final body = Rect.fromCenter(
      center: Offset.zero,
      width: s * 0.62,
      height: s * 0.9,
    );
    canvas.drawOval(body, Paint()..color = color);

    final crease = Path()
      ..moveTo(0, -s * 0.38)
      ..cubicTo(s * 0.2, -s * 0.14, -s * 0.2, s * 0.14, 0, s * 0.38);
    canvas.drawPath(
      crease,
      Paint()
        ..color = creaseColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.09
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(CoffeeBeanPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.creaseColor != creaseColor;
}
