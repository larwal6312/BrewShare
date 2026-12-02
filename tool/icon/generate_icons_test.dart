// Draws the launcher icon files into android/app/src/main/res.
//
// Run from the project root:  flutter test tool/icon/generate_icons_test.dart
// (It lives in tool/, not test/, so the normal test run doesn't rewrite files.)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'icon_painter.dart';

const _res = 'android/app/src/main/res';

Future<List<int>> _png(
  int px,
  void Function(ui.Canvas canvas, double size) draw,
) async {
  final recorder = ui.PictureRecorder();
  draw(ui.Canvas(recorder), px.toDouble());
  final image = await recorder.endRecording().toImage(px, px);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  testWidgets('generate launcher icons', (tester) async {
    await tester.runAsync(() async {
      // Adaptive icon layers are 108 dp; the old square icon is 48 dp.
      const densities = {
        'mdpi': 1.0,
        'hdpi': 1.5,
        'xhdpi': 2.0,
        'xxhdpi': 3.0,
        'xxxhdpi': 4.0,
      };
      for (final entry in densities.entries) {
        final dir = '$_res/mipmap-${entry.key}';
        final layer = (108 * entry.value).round();
        final legacy = (48 * entry.value).round();

        File(
          '$dir/ic_launcher_foreground.png',
        ).writeAsBytesSync(await _png(layer, (c, s) => paintEspressoCup(c, s)));
        File('$dir/ic_launcher_monochrome.png').writeAsBytesSync(
          await _png(layer, (c, s) => paintEspressoCup(c, s, mono: true)),
        );
        // Android before 8.0 has no adaptive icons: a plain square, with the
        // cup drawn a little larger since nothing crops it.
        File('$dir/ic_launcher.png').writeAsBytesSync(
          await _png(legacy, (c, s) {
            c.drawRect(
              ui.Rect.fromLTWH(0, 0, s, s),
              ui.Paint()..color = iconBackground,
            );
            c.save();
            // Scale up about the middle: p' = 1.4 * p - 0.2 * size.
            c.translate(-0.2 * s, -0.2 * s);
            c.scale(1.4);
            paintEspressoCup(c, s);
            c.restore();
          }),
        );
      }
      // A big version for the store listing and for checking by eye.
      File('tool/icon/preview.png').writeAsBytesSync(
        await _png(1024, (c, s) {
          c.drawRect(
            ui.Rect.fromLTWH(0, 0, s, s),
            ui.Paint()..color = iconBackground,
          );
          paintEspressoCup(c, s);
        }),
      );
    });
  });
}
