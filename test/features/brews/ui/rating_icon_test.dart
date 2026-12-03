import 'package:brewshare/core/widgets/coffee_bean_icon.dart';
import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/ui/rating_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<ColorScheme> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  return Theme.of(tester.element(find.byType(RatingIcon).first)).colorScheme;
}

void main() {
  testWidgets('coffee gets a bean in the accent colour', (tester) async {
    final scheme = await _pump(
      tester,
      const RatingIcon(kind: DrinkKind.coffee),
    );

    final bean = tester.widget<CoffeeBeanIcon>(find.byType(CoffeeBeanIcon));
    expect(bean.color, scheme.secondary);
    expect(bean.creaseColor, scheme.surface);
    expect(bean.size, 18);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('tea gets a leaf in the accent colour', (tester) async {
    final scheme = await _pump(tester, const RatingIcon(kind: DrinkKind.tea));

    final leaf = tester.widget<Icon>(find.byType(Icon));
    expect(leaf.icon, Icons.eco);
    expect(leaf.color, scheme.secondary);
    expect(leaf.size, 18);
    expect(find.byType(CoffeeBeanIcon), findsNothing);
  });

  testWidgets('takes a size', (tester) async {
    await _pump(
      tester,
      const Column(
        children: [
          RatingIcon(kind: DrinkKind.coffee, size: 24),
          RatingIcon(kind: DrinkKind.tea, size: 24),
        ],
      ),
    );

    expect(tester.widget<CoffeeBeanIcon>(find.byType(CoffeeBeanIcon)).size, 24);
    expect(tester.widget<Icon>(find.byType(Icon)).size, 24);
  });
}
