import 'dart:math' as math;
import 'dart:ui';

/// Colors of the launcher icon, from the app theme.
const iconBackground = Color(0xFF3B2A20);
const _cream = Color(0xFFF2E8DC);
const _coffee = Color(0xFFA8693A);

/// Draws the espresso cup (with saucer and steam) in the middle of a square
/// [size], keeping everything inside the middle 60%, the part Android never
/// crops from an adaptive icon.
///
/// With [mono] everything is one colour (the shape Android 13 tints for
/// themed icons).
void paintEspressoCup(Canvas canvas, double size, {bool mono = false}) {
  final s = size;
  final cream = Paint()
    ..color = mono ? const Color(0xFFFFFFFF) : _cream
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;
  final steam = Paint()
    ..color = mono ? const Color(0xFFFFFFFF) : _cream.withValues(alpha: 0.85)
    ..style = PaintingStyle.stroke
    ..strokeWidth = s * 0.028
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true;
  final handle = Paint()
    ..color = cream.color
    ..style = PaintingStyle.stroke
    ..strokeWidth = s * 0.035
    ..isAntiAlias = true;

  // Saucer.
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.24, s * 0.655, s * 0.52, s * 0.045),
      Radius.circular(s * 0.0225),
    ),
    cream,
  );

  // Handle, behind the cup.
  canvas.drawArc(
    Rect.fromLTWH(s * 0.60, s * 0.455, s * 0.17, s * 0.13),
    -math.pi / 2,
    math.pi,
    false,
    handle,
  );

  // Cup body: wide rim, rounded bottom.
  final body = Path()
    ..moveTo(s * 0.30, s * 0.445)
    ..lineTo(s * 0.70, s * 0.445)
    ..cubicTo(s * 0.70, s * 0.56, s * 0.66, s * 0.655, s * 0.58, s * 0.655)
    ..lineTo(s * 0.42, s * 0.655)
    ..cubicTo(s * 0.34, s * 0.655, s * 0.30, s * 0.56, s * 0.30, s * 0.445)
    ..close();
  canvas.drawPath(body, cream);

  // Coffee surface, a darker oval at the rim.
  canvas.drawOval(
    Rect.fromLTWH(s * 0.32, s * 0.432, s * 0.36, s * 0.04),
    Paint()
      ..color = mono ? const Color(0x80FFFFFF) : _coffee
      ..isAntiAlias = true,
  );

  // Three wisps of steam.
  for (final (x, top) in [(0.41, 0.30), (0.50, 0.25), (0.59, 0.30)]) {
    final path = Path()
      ..moveTo(s * x, s * (top + 0.11))
      ..cubicTo(
        s * (x - 0.035),
        s * (top + 0.075),
        s * (x + 0.035),
        s * (top + 0.04),
        s * x,
        s * top,
      );
    canvas.drawPath(path, steam);
  }
}
