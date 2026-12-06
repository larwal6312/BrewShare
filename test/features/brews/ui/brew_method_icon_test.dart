import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/ui/brew_method_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('espresso is a cup', () {
    expect(BrewMethod.espresso.icon, Icons.coffee);
  });

  test('pour-over is a funnel', () {
    expect(BrewMethod.pourOver.icon, Icons.filter_alt_outlined);
  });

  test('tea is a teacup', () {
    expect(BrewMethod.tea.icon, Icons.emoji_food_beverage_outlined);
  });

  test('gongfu is a small bowl, like a gaiwan', () {
    expect(BrewMethod.gongfu.icon, Icons.rice_bowl_outlined);
  });

  test('drip is a coffee maker', () {
    expect(BrewMethod.drip.icon, Icons.coffee_maker_outlined);
  });

  test('French press and AeroPress are drawn, so have no built-in icon', () {
    expect(BrewMethod.frenchPress.icon, isNull);
    expect(BrewMethod.aeroPress.icon, isNull);
  });

  test('every other method has its own built-in icon', () {
    const drawn = {BrewMethod.frenchPress, BrewMethod.aeroPress};
    final icons = BrewMethod.values
        .where((m) => !drawn.contains(m))
        .map((m) => m.icon)
        .toSet();
    expect(icons, hasLength(BrewMethod.values.length - drawn.length));
    expect(icons, isNot(contains(null)));
  });

  group('methodIcon', () {
    Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Center(child: child)),
      ),
    );

    testWidgets('shows a built-in method as an Icon', (tester) async {
      await pump(tester, methodIcon(BrewMethod.drip, size: 16));

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, Icons.coffee_maker_outlined);
      expect(icon.size, 16);
      expect(find.byType(FrenchPressIcon), findsNothing);
    });

    testWidgets('shows French press as the drawn icon', (tester) async {
      await pump(tester, methodIcon(BrewMethod.frenchPress, size: 16));

      expect(find.byType(Icon), findsNothing);
      expect(tester.getSize(find.byType(FrenchPressIcon)), const Size(16, 16));
    });

    testWidgets('shows AeroPress as its own drawn icon', (tester) async {
      await pump(tester, methodIcon(BrewMethod.aeroPress, size: 16));

      expect(find.byType(Icon), findsNothing);
      expect(find.byType(FrenchPressIcon), findsNothing);
      expect(tester.getSize(find.byType(AeroPressIcon)), const Size(16, 16));
    });

    testWidgets('the drawn icon is 24 wide unless told otherwise', (
      tester,
    ) async {
      await pump(tester, const FrenchPressIcon());

      expect(tester.getSize(find.byType(FrenchPressIcon)), const Size(24, 24));
    });

    testWidgets('the drawn icon follows the surrounding icon size', (
      tester,
    ) async {
      await pump(
        tester,
        const IconTheme(
          data: IconThemeData(size: 18),
          child: FrenchPressIcon(),
        ),
      );

      expect(tester.getSize(find.byType(FrenchPressIcon)), const Size(18, 18));
    });

    testWidgets('the key lands on the icon that is shown', (tester) async {
      await pump(
        tester,
        methodIcon(BrewMethod.frenchPress, key: const Key('k')),
      );

      expect(tester.widget(find.byKey(const Key('k'))), isA<FrenchPressIcon>());
    });
  });
}
