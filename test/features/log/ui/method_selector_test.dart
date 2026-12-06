import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/log/ui/method_selector.dart';
import 'package:brewshare/features/brews/ui/brew_method_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

late List<BrewMethod> _picked;

Future<void> _pump(WidgetTester tester, BrewMethod value) {
  _picked = [];
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MethodSelector(value: value, onChanged: _picked.add),
      ),
    ),
  );
}

ChoiceChip _chip(WidgetTester tester, BrewMethod m) =>
    tester.widget<ChoiceChip>(find.byKey(Key('method-${m.name}')));

void main() {
  // Changed in tea step 2: chips are for the methods the form can log, no
  // longer every method.
  testWidgets('shows a chip with name and icon for every loggable method', (
    tester,
  ) async {
    await _pump(tester, BrewMethod.espresso);

    expect(find.byType(ChoiceChip), findsNWidgets(loggableMethods.length));
    expect(find.text('Espresso'), findsOneWidget);
    expect(find.text('Pour-over'), findsOneWidget);
    expect(find.byIcon(Icons.coffee), findsOneWidget);
    expect(find.byIcon(Icons.filter_alt_outlined), findsOneWidget);
  });

  // Changed in tea step 8 (tea) and drip step 2 (drip): each joins once its
  // fields are on the form.
  test('the form logs every method but gongfu, in that order', () {
    expect(loggableMethods, [
      BrewMethod.espresso,
      BrewMethod.pourOver,
      BrewMethod.tea,
      BrewMethod.drip,
      BrewMethod.frenchPress,
      BrewMethod.aeroPress,
    ]);
  });

  // Gongfu is logged from tea step 13, when the form has its fields.
  testWidgets('gongfu has no chip yet', (tester) async {
    await _pump(tester, BrewMethod.espresso);

    expect(loggableMethods, isNot(contains(BrewMethod.gongfu)));
    expect(find.byKey(const Key('method-gongfu')), findsNothing);
    expect(find.text('Gongfu'), findsNothing);
  });

  // Changed in drip step 2: drip is on the form now, so it gets its chip.
  testWidgets('drip has a chip with the coffee maker icon', (tester) async {
    await _pump(tester, BrewMethod.espresso);

    expect(find.byKey(const Key('method-drip')), findsOneWidget);
    expect(find.text('Drip'), findsOneWidget);
    expect(find.byIcon(Icons.coffee_maker_outlined), findsOneWidget);
  });

  testWidgets('French press and AeroPress have chips with their icons', (
    tester,
  ) async {
    await _pump(tester, BrewMethod.espresso);

    expect(find.byKey(const Key('method-frenchPress')), findsOneWidget);
    expect(find.text('French press'), findsOneWidget);
    expect(find.byType(FrenchPressIcon), findsOneWidget);
    expect(find.byKey(const Key('method-aeroPress')), findsOneWidget);
    expect(find.text('AeroPress'), findsOneWidget);
    expect(find.byType(AeroPressIcon), findsOneWidget);
  });

  testWidgets('tea has a chip with the teacup icon', (tester) async {
    await _pump(tester, BrewMethod.espresso);

    expect(find.byKey(const Key('method-tea')), findsOneWidget);
    expect(find.text('Tea'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_food_beverage_outlined), findsOneWidget);
  });

  testWidgets('tapping tea reports it', (tester) async {
    await _pump(tester, BrewMethod.pourOver);

    await tester.tap(find.text('Tea'));

    expect(_picked, [BrewMethod.tea]);
  });

  testWidgets('only the given method is selected', (tester) async {
    await _pump(tester, BrewMethod.pourOver);

    expect(_chip(tester, BrewMethod.pourOver).selected, isTrue);
    expect(_chip(tester, BrewMethod.espresso).selected, isFalse);
  });

  testWidgets('no tick covers the icon of the chosen chip', (tester) async {
    await _pump(tester, BrewMethod.espresso);

    for (final m in loggableMethods) {
      expect(_chip(tester, m).showCheckmark, isFalse, reason: m.name);
    }
    expect(find.byIcon(Icons.coffee), findsOneWidget);
  });

  testWidgets('tapping another method reports it', (tester) async {
    await _pump(tester, BrewMethod.espresso);

    await tester.tap(find.text('Pour-over'));

    expect(_picked, [BrewMethod.pourOver]);
  });

  testWidgets('tapping the chosen method again changes nothing', (
    tester,
  ) async {
    await _pump(tester, BrewMethod.espresso);

    await tester.tap(find.text('Espresso'));

    expect(_picked, isEmpty);
  });
}
