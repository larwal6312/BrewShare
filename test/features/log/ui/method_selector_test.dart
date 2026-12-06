import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/ui/brew_method_icon.dart';
import 'package:brewshare/features/log/ui/method_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/method_picker.dart';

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

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('method-field')));
  await tester.pumpAndSettle();
}

/// The items of the open menu, in order.
List<String> _menuLabels(WidgetTester tester) => [
  for (final m in loggableMethods)
    tester
        .widget<Text>(
          find
              .descendant(
                of: find.byKey(Key('method-${m.name}')).last,
                matching: find.byType(Text),
              )
              .first,
        )
        .data!,
];

void main() {
  testWidgets('is a dropdown labelled Brew method', (tester) async {
    await _pump(tester, BrewMethod.espresso);

    expect(find.byKey(const Key('method-field')), findsOneWidget);
    expect(find.text('Brew method'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('shows the chosen method with its icon, closed', (tester) async {
    await _pump(tester, BrewMethod.pourOver);

    expect(shownMethod(tester), BrewMethod.pourOver);
    expect(find.text('Pour-over'), findsOneWidget);
    expect(find.byIcon(Icons.filter_alt_outlined), findsOneWidget);
    expect(find.text('Espresso'), findsNothing);
  });

  // Changed in tea step 8 (tea) and drip step 2 (drip): each joins once its
  // fields are on the form.
  test('the form logs every method but gongfu, coffee first and tea last', () {
    expect(loggableMethods, [
      BrewMethod.espresso,
      BrewMethod.pourOver,
      BrewMethod.drip,
      BrewMethod.frenchPress,
      BrewMethod.aeroPress,
      BrewMethod.coldBrew,
      BrewMethod.tea,
    ]);
  });

  testWidgets('the menu lists every loggable method, in order', (tester) async {
    await _pump(tester, BrewMethod.espresso);
    await _open(tester);

    expect(_menuLabels(tester), [
      'Espresso',
      'Pour-over',
      'Drip',
      'French press',
      'AeroPress',
      'Cold brew',
      'Tea',
    ]);
  });

  testWidgets('every menu item has its method\'s icon', (tester) async {
    await _pump(tester, BrewMethod.espresso);
    await _open(tester);

    // The chosen method is shown twice, closed and in the menu.
    expect(find.byIcon(Icons.coffee), findsNWidgets(2));
    expect(find.byIcon(Icons.filter_alt_outlined), findsOneWidget);
    expect(find.byIcon(Icons.coffee_maker_outlined), findsOneWidget);
    expect(find.byType(FrenchPressIcon), findsOneWidget);
    expect(find.byType(AeroPressIcon), findsOneWidget);
    expect(find.byIcon(Icons.ac_unit), findsOneWidget);
    expect(find.byIcon(Icons.emoji_food_beverage_outlined), findsOneWidget);
  });

  // Gongfu is logged from tea step 13, when the form has its fields.
  testWidgets('gongfu is not in the menu yet', (tester) async {
    await _pump(tester, BrewMethod.espresso);
    await _open(tester);

    expect(loggableMethods, isNot(contains(BrewMethod.gongfu)));
    expect(find.byKey(const Key('method-gongfu')), findsNothing);
    expect(find.text('Gongfu'), findsNothing);
  });

  testWidgets('picking tea reports it', (tester) async {
    await _pump(tester, BrewMethod.pourOver);

    await pickMethod(tester, 'tea');

    expect(_picked, [BrewMethod.tea]);
  });

  testWidgets('picking another method reports it', (tester) async {
    await _pump(tester, BrewMethod.espresso);

    await pickMethodLabel(tester, 'Pour-over');

    expect(_picked, [BrewMethod.pourOver]);
  });

  testWidgets('picking the chosen method again changes nothing', (
    tester,
  ) async {
    await _pump(tester, BrewMethod.espresso);

    await pickMethod(tester, 'espresso');

    expect(_picked, isEmpty);
  });
}
