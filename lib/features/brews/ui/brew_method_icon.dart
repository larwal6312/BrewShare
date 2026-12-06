import 'package:material_ui/material_ui.dart';

import '../domain/brew_method.dart';

/// The icon shown with each method. Always shown next to the method's name,
/// never on its own.
///
/// Show it with [methodIcon]: French press and AeroPress have no built-in
/// icon, so they are drawn instead (see [FrenchPressIcon] and
/// [AeroPressIcon]) and have no [icon].
extension BrewMethodIcon on BrewMethod {
  /// The built-in icon, or null for a method that is drawn by hand.
  IconData? get icon => switch (this) {
    BrewMethod.espresso => Icons.coffee,
    // A funnel, the closest built-in shape to a pour-over cone.
    BrewMethod.pourOver => Icons.filter_alt_outlined,
    // A teacup with a tea bag tag.
    BrewMethod.tea => Icons.emoji_food_beverage_outlined,
    // A small bowl, the closest built-in shape to a gaiwan.
    BrewMethod.gongfu => Icons.rice_bowl_outlined,
    BrewMethod.drip => Icons.coffee_maker_outlined,
    // Drawn: see [FrenchPressIcon].
    BrewMethod.frenchPress => null,
    // Drawn: see [AeroPressIcon].
    BrewMethod.aeroPress => null,
    // A snowflake: it is brewed cold.
    BrewMethod.coldBrew => Icons.ac_unit,
  };
}

/// [method]'s icon, sized and colored like an [Icon]: [size] and [color] fall
/// back to the surrounding [IconTheme], so it fits wherever an icon does (a
/// chip's avatar, an app bar title).
///
/// A function, not a widget, so the [key] sits on the [Icon] or the
/// [FrenchPressIcon] itself and a finder reaches it directly.
Widget methodIcon(BrewMethod method, {Key? key, double? size, Color? color}) {
  final icon = method.icon;
  if (icon != null) return Icon(icon, key: key, size: size, color: color);
  return switch (method) {
    BrewMethod.aeroPress => AeroPressIcon(key: key, size: size, color: color),
    _ => FrenchPressIcon(key: key, size: size, color: color),
  };
}

/// An icon drawn on a 24 x 24 grid with a [CustomPainter], sized and colored
/// like an [Icon]: [size] and [color] fall back to the surrounding
/// [IconTheme].
abstract class _DrawnIcon extends StatelessWidget {
  const _DrawnIcon({this.size, this.color, super.key});

  final double? size;
  final Color? color;

  /// Draws the shapes with [line], a round-capped outline brush.
  void draw(Canvas canvas, Paint line);

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 24;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _DrawnIconPainter(
          draw,
          color: color ?? theme.color ?? const Color(0xFF000000),
        ),
      ),
    );
  }
}

class _DrawnIconPainter extends CustomPainter {
  const _DrawnIconPainter(this.draw, {required this.color});

  final void Function(Canvas canvas, Paint line) draw;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    draw(
      canvas,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  // The shapes are fixed, so only a new color needs a repaint.
  @override
  bool shouldRepaint(_DrawnIconPainter old) => old.color != color;
}

/// A French press: a beaker with a handle, a lid and a plunger rod with a
/// knob, drawn as an outline to match the built-in icons.
class FrenchPressIcon extends _DrawnIcon {
  const FrenchPressIcon({super.size, super.color, super.key});

  @override
  void draw(Canvas canvas, Paint line) {
    // The beaker.
    canvas.drawRRect(
      RRect.fromLTRBR(4.5, 8, 15.5, 21, const Radius.circular(1.5)),
      line,
    );
    // The handle, on the right.
    canvas.drawPath(
      Path()
        ..moveTo(15.5, 10.5)
        ..cubicTo(21, 10.5, 21, 17.5, 15.5, 17.5),
      line,
    );
    // The lid, a little wider than the beaker.
    canvas.drawLine(const Offset(3.5, 5.5), const Offset(16.5, 5.5), line);
    // The plunger rod and its knob.
    canvas.drawLine(const Offset(10, 5.5), const Offset(10, 2.5), line);
    canvas.drawLine(const Offset(7.5, 2.5), const Offset(12.5, 2.5), line);
    // The plunger's mesh, inside the beaker.
    canvas.drawLine(const Offset(4.5, 13), const Offset(15.5, 13), line);
  }
}

/// An AeroPress: the tall chamber standing on a cup, with its plunger pushed
/// in from the top.
class AeroPressIcon extends _DrawnIcon {
  const AeroPressIcon({super.size, super.color, super.key});

  @override
  void draw(Canvas canvas, Paint line) {
    // The cup, tapering to its base.
    canvas.drawPath(
      Path()
        ..moveTo(5.5, 15.5)
        ..lineTo(7, 21)
        ..lineTo(17, 21)
        ..lineTo(18.5, 15.5),
      line,
    );
    // The chamber, with its flange resting on the cup's rim.
    canvas.drawRRect(
      RRect.fromLTRBR(8, 6, 16, 15.5, const Radius.circular(1)),
      line,
    );
    canvas.drawLine(const Offset(5.5, 15.5), const Offset(18.5, 15.5), line);
    // The plunger: a cap, and a stem going down into the chamber.
    canvas.drawLine(const Offset(8.5, 2.5), const Offset(15.5, 2.5), line);
    canvas.drawRect(const Rect.fromLTRB(10.5, 2.5, 13.5, 10), line);
  }
}
