import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:brewshare/core/widgets/coffee_bean_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _bean = Color(0xFFA8693A);
const _crease = Color(0xFFF5F4EE);

void main() {
  testWidgets('is square at the requested size', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: CoffeeBeanIcon(color: _bean, creaseColor: _crease, size: 24),
        ),
      ),
    );

    expect(tester.getSize(find.byType(CoffeeBeanIcon)), const Size(24, 24));
  });

  testWidgets('defaults to 18 logical pixels', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: CoffeeBeanIcon(color: _bean, creaseColor: _crease),
        ),
      ),
    );

    expect(tester.getSize(find.byType(CoffeeBeanIcon)), const Size(18, 18));
  });

  group('painting', () {
    Future<ByteData> render(WidgetTester tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: RepaintBoundary(
              key: key,
              child: const CoffeeBeanIcon(
                color: _bean,
                creaseColor: _crease,
                size: 100,
              ),
            ),
          ),
        ),
      );
      final data = await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        return image.toByteData(format: ui.ImageByteFormat.rawRgba);
      });
      return data!;
    }

    List<int> pixel(ByteData data, int x, int y) {
      final i = (y * 100 + x) * 4;
      return [for (var k = 0; k < 4; k++) data.getUint8(i + k)];
    }

    testWidgets('fills the body with the bean color', (tester) async {
      final data = await render(tester);
      // Off the crease, inside the body: 20px from center toward upper right.
      final p = pixel(data, 64, 36);
      expect(p, [0xA8, 0x69, 0x3A, 0xFF]);
    });

    testWidgets('leaves the corners transparent', (tester) async {
      final data = await render(tester);
      expect(pixel(data, 99, 0)[3], 0);
      expect(pixel(data, 0, 99)[3], 0);
    });

    testWidgets('draws the crease in the crease color at the center', (
      tester,
    ) async {
      final data = await render(tester);
      final p = pixel(data, 50, 50);
      expect(p, [0xF5, 0xF4, 0xEE, 0xFF]);
    });
  });

  group('CoffeeBeanPainter.shouldRepaint', () {
    const base = CoffeeBeanPainter(color: _bean, creaseColor: _crease);

    test('is false when nothing changed', () {
      expect(
        base.shouldRepaint(
          const CoffeeBeanPainter(color: _bean, creaseColor: _crease),
        ),
        isFalse,
      );
    });

    test('is true when the bean color changes', () {
      expect(
        base.shouldRepaint(
          const CoffeeBeanPainter(color: Colors.red, creaseColor: _crease),
        ),
        isTrue,
      );
    });

    test('is true when the crease color changes', () {
      expect(
        base.shouldRepaint(
          const CoffeeBeanPainter(color: _bean, creaseColor: Colors.red),
        ),
        isTrue,
      );
    });
  });
}
