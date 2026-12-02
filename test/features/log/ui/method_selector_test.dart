import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/log/ui/method_selector.dart';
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
  testWidgets('shows a chip with name and icon for every method', (
    tester,
  ) async {
    await _pump(tester, BrewMethod.espresso);

    expect(find.byType(ChoiceChip), findsNWidgets(BrewMethod.values.length));
    expect(find.text('Espresso'), findsOneWidget);
    expect(find.text('Pour-over'), findsOneWidget);
    expect(find.byIcon(Icons.coffee), findsOneWidget);
    expect(find.byIcon(Icons.filter_alt_outlined), findsOneWidget);
  });

  testWidgets('only the given method is selected', (tester) async {
    await _pump(tester, BrewMethod.pourOver);

    expect(_chip(tester, BrewMethod.pourOver).selected, isTrue);
    expect(_chip(tester, BrewMethod.espresso).selected, isFalse);
  });

  testWidgets('no tick covers the icon of the chosen chip', (tester) async {
    await _pump(tester, BrewMethod.espresso);

    for (final m in BrewMethod.values) {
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
