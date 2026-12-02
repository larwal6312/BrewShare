import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/ui/bag_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 1, 15);

Bag _bag({DateTime? roast, double? size}) => Bag(
  id: 'g1',
  beanId: 'a',
  addedAt: DateTime(2026, 11, 22, 9),
  roastDate: roast,
  sizeG: size,
);

Future<void> _pump(
  WidgetTester tester,
  Bag bag, {
  double usedG = 0,
  bool isCurrent = false,
  DateTime? removalDate,
  VoidCallback? onTap,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: BagTile(
        bag: bag,
        now: _now,
        usedG: usedG,
        isCurrent: isCurrent,
        removalDate: removalDate,
        onTap: onTap,
      ),
    ),
  ),
);

LinearProgressIndicator _bar(WidgetTester tester) => tester
    .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));

void main() {
  group('title', () {
    testWidgets('is the roast date when known', (tester) async {
      await _pump(tester, _bag(roast: DateTime(2026, 11, 20)));

      expect(find.text('Roasted Nov 20, 2026'), findsOneWidget);
      expect(find.textContaining('Added'), findsNothing);
    });

    testWidgets('falls back to the day the bag was added', (tester) async {
      await _pump(tester, _bag());

      expect(find.text('Added Nov 22, 2026'), findsOneWidget);
      expect(find.textContaining('Roasted'), findsNothing);
    });
  });

  group('days off roast', () {
    testWidgets('says how many days', (tester) async {
      await _pump(tester, _bag(roast: DateTime(2026, 11, 19)));
      expect(find.text('12 days off roast'), findsOneWidget);
    });

    testWidgets('says "Roasted today" and "Roasted yesterday"', (tester) async {
      await _pump(tester, _bag(roast: DateTime(2026, 12, 1)));
      expect(find.text('Roasted today'), findsOneWidget);

      await _pump(tester, _bag(roast: DateTime(2026, 11, 30)));
      expect(find.text('Roasted yesterday'), findsOneWidget);
    });

    testWidgets('says nothing without a roast date or for a future one', (
      tester,
    ) async {
      await _pump(tester, _bag());
      expect(find.textContaining('off roast'), findsNothing);

      await _pump(tester, _bag(roast: DateTime(2026, 12, 9)));
      expect(find.textContaining('off roast'), findsNothing);
    });
  });

  group('in use label', () {
    testWidgets('shows on the current bag', (tester) async {
      await _pump(tester, _bag(), isCurrent: true);
      expect(find.byKey(const Key('in-use-label')), findsOneWidget);
      expect(find.text('In use'), findsOneWidget);
    });

    testWidgets('is absent otherwise', (tester) async {
      await _pump(tester, _bag());
      expect(find.byKey(const Key('in-use-label')), findsNothing);
    });
  });

  group('amount left', () {
    testWidgets('an untouched bag is full', (tester) async {
      await _pump(tester, _bag(size: 250));

      expect(find.text('250 g left'), findsOneWidget);
      expect(_bar(tester).value, 1);
    });

    testWidgets('takes the grams used off', (tester) async {
      await _pump(tester, _bag(size: 250), usedG: 140);

      expect(find.text('110 g left'), findsOneWidget);
      expect(_bar(tester).value, closeTo(0.44, 1e-9));
    });

    testWidgets('keeps a decimal when there is one', (tester) async {
      await _pump(tester, _bag(size: 250), usedG: 139.5);
      expect(find.text('110.5 g left'), findsOneWidget);
    });

    testWidgets('shows no bar when the size is unknown', (tester) async {
      await _pump(tester, _bag(), usedG: 50);

      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.textContaining('left'), findsNothing);
    });
  });

  group('tapping', () {
    testWidgets('calls onTap', (tester) async {
      var taps = 0;
      await _pump(tester, _bag(), onTap: () => taps++);

      await tester.tap(find.byType(BagTile));

      expect(taps, 1);
    });

    testWidgets('does nothing without onTap', (tester) async {
      await _pump(tester, _bag());

      await tester.tap(find.byType(BagTile));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('a used-up bag', () {
    final roasted = DateTime(2026, 10, 3);

    TextDecoration? titleDecoration(WidgetTester tester, String title) =>
        tester.widget<Text>(find.text(title)).style?.decoration;

    testWidgets('has its title struck through', (tester) async {
      await _pump(tester, _bag(roast: roasted, size: 250), usedG: 250);

      expect(
        titleDecoration(tester, 'Roasted Oct 3, 2026'),
        TextDecoration.lineThrough,
      );
    });

    testWidgets('a bag with beans left is not struck through', (tester) async {
      await _pump(tester, _bag(roast: roasted, size: 250), usedG: 249);

      expect(
        titleDecoration(tester, 'Roasted Oct 3, 2026'),
        isNot(TextDecoration.lineThrough),
      );
    });

    testWidgets('says when it will be removed', (tester) async {
      await _pump(
        tester,
        _bag(roast: roasted, size: 250),
        usedG: 250,
        removalDate: DateTime(2026, 12, 31),
      );

      expect(find.byKey(const Key('used-up-note')), findsOneWidget);
      expect(find.text('Used up. Removed on Dec 31, 2026'), findsOneWidget);
    });

    testWidgets('says it will be removed soon once the day has come', (
      tester,
    ) async {
      await _pump(
        tester,
        _bag(roast: roasted, size: 250),
        usedG: 250,
        removalDate: DateTime(2026, 12, 1),
      );

      expect(find.text('Used up. Removed soon'), findsOneWidget);
    });

    testWidgets('says "removed soon" when no date is known', (tester) async {
      await _pump(tester, _bag(roast: roasted, size: 250), usedG: 250);

      expect(find.text('Used up. Removed soon'), findsOneWidget);
    });

    testWidgets('shows no bar, no amount and no days off roast', (
      tester,
    ) async {
      await _pump(tester, _bag(roast: roasted, size: 250), usedG: 250);

      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.textContaining('g left'), findsNothing);
      expect(find.textContaining('off roast'), findsNothing);
    });

    testWidgets('is never marked "In use"', (tester) async {
      await _pump(tester, _bag(size: 250), usedG: 250, isCurrent: true);

      expect(find.byKey(const Key('in-use-label')), findsNothing);
    });

    testWidgets('using more than it holds counts as used up', (tester) async {
      await _pump(tester, _bag(size: 250), usedG: 400);

      expect(find.byKey(const Key('used-up-note')), findsOneWidget);
    });

    testWidgets('a bag with 0.04 g left is used up, with 0.05 g it is not', (
      tester,
    ) async {
      await _pump(tester, _bag(size: 250), usedG: 249.96);
      expect(find.byKey(const Key('used-up-note')), findsOneWidget);

      await _pump(tester, _bag(size: 250), usedG: 249.9);
      expect(find.byKey(const Key('used-up-note')), findsNothing);
    });

    testWidgets('a bag of unknown size is never used up', (tester) async {
      await _pump(tester, _bag(), usedG: 5000);

      expect(find.byKey(const Key('used-up-note')), findsNothing);
    });

    testWidgets('can still be tapped', (tester) async {
      var taps = 0;
      await _pump(tester, _bag(size: 250), usedG: 250, onTap: () => taps++);

      await tester.tap(find.byType(BagTile));

      expect(taps, 1);
    });
  });
}
