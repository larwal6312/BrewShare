import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/ui/bean_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 1, 15);

Bag _bag({DateTime? roast, double? size}) => Bag(
  id: 'g1',
  beanId: 'a',
  addedAt: DateTime(2026, 11, 1),
  roastDate: roast,
  sizeG: size,
);

Future<void> _pump(
  WidgetTester tester,
  Bean bean, {
  Bag? bag,
  double usedG = 0,
  bool allUsedUp = false,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: BeanCard(
        bean: bean,
        bag: bag,
        now: _now,
        usedG: usedG,
        allUsedUp: allUsedUp,
      ),
    ),
  ),
);

void main() {
  testWidgets('a bean with only a name shows just the name', (tester) async {
    await _pump(tester, const Bean(id: 'a', name: 'Guji Natural'));

    expect(find.text('Guji Natural'), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  group('roaster and origin', () {
    testWidgets('are shown together', (tester) async {
      await _pump(
        tester,
        const Bean(id: 'a', name: 'Guji', roaster: 'Onyx', origin: 'Ethiopia'),
      );
      expect(find.text('Onyx · Ethiopia'), findsOneWidget);
    });

    testWidgets('roaster alone', (tester) async {
      await _pump(tester, const Bean(id: 'a', name: 'Guji', roaster: 'Onyx'));
      expect(find.text('Onyx'), findsOneWidget);
    });

    testWidgets('origin alone', (tester) async {
      await _pump(tester, const Bean(id: 'a', name: 'Guji', origin: 'Kenya'));
      expect(find.text('Kenya'), findsOneWidget);
    });
  });

  testWidgets('shows the roast level', (tester) async {
    await _pump(
      tester,
      const Bean(id: 'a', name: 'Guji', roastLevel: RoastLevel.light),
    );
    expect(find.text('Light'), findsOneWidget);
  });

  group('days off roast, from the current bag', () {
    const bean = Bean(id: 'a', name: 'Guji');

    testWidgets('roasted today', (tester) async {
      await _pump(tester, bean, bag: _bag(roast: DateTime(2026, 12, 1)));
      expect(find.text('Roasted today'), findsOneWidget);
    });

    testWidgets('roasted yesterday', (tester) async {
      await _pump(tester, bean, bag: _bag(roast: DateTime(2026, 11, 30)));
      expect(find.text('Roasted yesterday'), findsOneWidget);
    });

    testWidgets('roasted some days ago', (tester) async {
      await _pump(tester, bean, bag: _bag(roast: DateTime(2026, 11, 19)));
      expect(find.text('12 days off roast'), findsOneWidget);
    });

    testWidgets('says nothing when the bag has no roast date', (tester) async {
      await _pump(tester, bean, bag: _bag());
      expect(find.textContaining('off roast'), findsNothing);
      expect(find.textContaining('Roasted'), findsNothing);
    });

    testWidgets('says nothing when the bean has no bag', (tester) async {
      await _pump(tester, bean);
      expect(find.textContaining('off roast'), findsNothing);
      expect(find.textContaining('Roasted'), findsNothing);
    });

    testWidgets('says nothing for a roast date in the future', (tester) async {
      await _pump(tester, bean, bag: _bag(roast: DateTime(2026, 12, 5)));
      expect(find.textContaining('off roast'), findsNothing);
      expect(find.textContaining('Roasted'), findsNothing);
    });
  });

  group('amount left in the current bag', () {
    const bean = Bean(id: 'a', name: 'Guji');

    LinearProgressIndicator bar(WidgetTester tester) => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));

    testWidgets('a bag nothing has been used from is full', (tester) async {
      await _pump(tester, bean, bag: _bag(size: 250));

      expect(find.text('250 g left'), findsOneWidget);
      expect(bar(tester).value, 1);
    });

    testWidgets('takes the grams used off the bag', (tester) async {
      await _pump(tester, bean, bag: _bag(size: 250), usedG: 140);

      expect(find.text('110 g left'), findsOneWidget);
      expect(bar(tester).value, closeTo(0.44, 1e-9));
    });

    testWidgets('keeps a decimal when there is one', (tester) async {
      await _pump(tester, bean, bag: _bag(size: 250), usedG: 139.5);
      expect(find.text('110.5 g left'), findsOneWidget);
    });

    testWidgets('an empty bag shows 0 g and an empty bar', (tester) async {
      await _pump(tester, bean, bag: _bag(size: 250), usedG: 250);

      expect(find.text('0 g left'), findsOneWidget);
      expect(bar(tester).value, 0);
    });

    testWidgets('using more than the bag holds shows 0 g, not a negative', (
      tester,
    ) async {
      await _pump(tester, bean, bag: _bag(size: 250), usedG: 400);

      expect(find.text('0 g left'), findsOneWidget);
      expect(bar(tester).value, 0);
    });

    testWidgets(
      'shows no bar when the bag size is unknown, whatever was used',
      (tester) async {
        await _pump(tester, bean, bag: _bag(), usedG: 50);

        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(find.textContaining('left'), findsNothing);
      },
    );

    testWidgets('shows no bar when the bean has no bag', (tester) async {
      await _pump(tester, bean, usedG: 50);

      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
  });

  testWidgets('shows everything for a fully filled-in bean and bag', (
    tester,
  ) async {
    await _pump(
      tester,
      const Bean(
        id: 'a',
        name: 'Guji Natural',
        roaster: 'Onyx',
        origin: 'Ethiopia',
        roastLevel: RoastLevel.medium,
      ),
      bag: _bag(roast: DateTime(2026, 11, 29), size: 340),
      usedG: 170,
    );

    for (final text in [
      'Guji Natural',
      'Onyx · Ethiopia',
      'Medium',
      '2 days off roast',
      '170 g left',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  group('tapping', () {
    testWidgets('calls onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BeanCard(
              bean: const Bean(id: 'a', name: 'Guji'),
              now: _now,
              onTap: () => taps++,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(BeanCard));

      expect(taps, 1);
    });

    testWidgets('does nothing without onTap', (tester) async {
      await _pump(tester, const Bean(id: 'a', name: 'Guji'));

      await tester.tap(find.byType(BeanCard));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('when every bag is used up', () {
    const bean = Bean(id: 'a', name: 'Guji', roaster: 'Onyx');

    testWidgets('says so, instead of the freshness and amount', (tester) async {
      await _pump(tester, bean, allUsedUp: true);

      expect(find.byKey(const Key('all-used-up')), findsOneWidget);
      expect(find.text('All bags used up'), findsOneWidget);
      expect(find.textContaining('off roast'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('still shows the name and details', (tester) async {
      await _pump(tester, bean, allUsedUp: true);

      expect(find.text('Guji'), findsOneWidget);
      expect(find.text('Onyx'), findsOneWidget);
    });

    testWidgets('does not appear when a bag is in use', (tester) async {
      await _pump(tester, bean, bag: _bag(size: 250));

      expect(find.byKey(const Key('all-used-up')), findsNothing);
    });

    testWidgets('does not appear for a bean with no bags at all', (
      tester,
    ) async {
      await _pump(tester, bean);

      expect(find.byKey(const Key('all-used-up')), findsNothing);
    });
  });
}
