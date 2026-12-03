import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/log/ui/taste_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  DrinkKind kind = DrinkKind.coffee,
  Taste? value,
  ValueChanged<Taste?>? onChanged,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: TasteSelector(
        kind: kind,
        value: value,
        onChanged: onChanged ?? (_) {},
      ),
    ),
  ),
);

bool _selected(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

List<String> _labels(WidgetTester tester) => [
  for (final chip in tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)))
    (chip.label as Text).data!,
];

void main() {
  group('coffee', () {
    testWidgets('shows the four coffee tastes, in order', (tester) async {
      await _pump(tester);

      expect(_labels(tester), ['Sour', 'Balanced', 'Bitter', 'Weak']);
    });

    testWidgets('nothing is selected when value is null', (tester) async {
      await _pump(tester);

      for (final taste in Taste.forDrink(DrinkKind.coffee)) {
        expect(_selected(tester, taste.label), isFalse);
      }
    });

    testWidgets('only the current value is selected', (tester) async {
      await _pump(tester, value: Taste.bitter);

      expect(_selected(tester, 'Bitter'), isTrue);
      expect(_selected(tester, 'Sour'), isFalse);
      expect(_selected(tester, 'Balanced'), isFalse);
      expect(_selected(tester, 'Weak'), isFalse);
    });

    testWidgets('tapping an unselected chip reports that taste', (
      tester,
    ) async {
      Taste? reported;
      var calls = 0;
      await _pump(
        tester,
        onChanged: (t) {
          reported = t;
          calls++;
        },
      );

      await tester.tap(find.text('Sour'));

      expect(reported, Taste.sour);
      expect(calls, 1);
    });

    testWidgets('tapping the selected chip clears the taste', (tester) async {
      Taste? reported = Taste.sour;
      await _pump(tester, value: Taste.sour, onChanged: (t) => reported = t);

      await tester.tap(find.text('Sour'));

      expect(reported, isNull);
    });
  });

  group('tea', () {
    testWidgets('shows the four tea tastes, in order', (tester) async {
      await _pump(tester, kind: DrinkKind.tea);

      expect(_labels(tester), ['Weak', 'Balanced', 'Strong', 'Astringent']);
    });

    testWidgets('tapping a tea taste reports it', (tester) async {
      Taste? reported;
      await _pump(tester, kind: DrinkKind.tea, onChanged: (t) => reported = t);

      await tester.tap(find.text('Astringent'));

      expect(reported, Taste.astringent);
    });

    testWidgets('the current tea taste is selected', (tester) async {
      await _pump(tester, kind: DrinkKind.tea, value: Taste.strong);

      expect(_selected(tester, 'Strong'), isTrue);
      expect(_selected(tester, 'Weak'), isFalse);
    });

    testWidgets('a coffee taste it does not offer shows nothing selected', (
      tester,
    ) async {
      await _pump(tester, kind: DrinkKind.tea, value: Taste.sour);

      expect(find.text('Sour'), findsNothing);
      for (final taste in Taste.forDrink(DrinkKind.tea)) {
        expect(_selected(tester, taste.label), isFalse);
      }
    });
  });
}
