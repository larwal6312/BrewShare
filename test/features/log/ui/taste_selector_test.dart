import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/log/ui/taste_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  Taste? value,
  ValueChanged<Taste?>? onChanged,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: TasteSelector(value: value, onChanged: onChanged ?? (_) {}),
    ),
  ),
);

bool _selected(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  testWidgets('shows a chip for every taste', (tester) async {
    await _pump(tester);

    for (final taste in Taste.values) {
      expect(find.widgetWithText(ChoiceChip, taste.label), findsOneWidget);
    }
  });

  testWidgets('nothing is selected when value is null', (tester) async {
    await _pump(tester);

    for (final taste in Taste.values) {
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

  testWidgets('tapping an unselected chip reports that taste', (tester) async {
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
}
