import 'package:brewshare/core/widgets/coffee_bean_icon.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Brew brew) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: BrewCard(brew: brew)),
  ),
);

Brew _brew({
  double dose = 18,
  double out = 36,
  int? time,
  double? rating,
  Taste? taste,
}) => Brew(
  id: 'a',
  brewedAt: DateTime(2026, 12, 1),
  doseG: dose,
  details: EspressoDetails(yieldG: out, shotTimeS: time),
  rating: rating,
  taste: taste,
);

void main() {
  testWidgets('shows the minimal brew: title, dose, yield, ratio', (
    tester,
  ) async {
    await _pump(tester, _brew());

    expect(find.text('Espresso'), findsOneWidget);
    expect(find.text('18 g in, 36 g out'), findsOneWidget);
    expect(find.text('1:2.0'), findsOneWidget);
  });

  testWidgets('shows shot time, rating and taste when present', (tester) async {
    await _pump(tester, _brew(time: 28, rating: 8.5, taste: Taste.balanced));

    expect(find.text('18 g in, 36 g out, 28 s'), findsOneWidget);
    expect(find.text('8.5'), findsOneWidget);
    expect(find.text('1:2.0 · Balanced'), findsOneWidget);
  });

  testWidgets('shows a whole-number rating without a decimal', (tester) async {
    await _pump(tester, _brew(rating: 9));
    expect(find.text('9'), findsOneWidget);
  });

  testWidgets('shows a coffee bean next to the rating', (tester) async {
    await _pump(tester, _brew(rating: 8.5));

    expect(find.byType(CoffeeBeanIcon), findsOneWidget);
    final bean = tester.widget<CoffeeBeanIcon>(find.byType(CoffeeBeanIcon));
    final scheme = Theme.of(tester.element(find.byType(BrewCard))).colorScheme;
    expect(bean.color, scheme.secondary);
    expect(bean.creaseColor, scheme.surface);
  });

  testWidgets('describes the rating for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _brew(rating: 8.5));

    expect(
      find.bySemanticsLabel(RegExp(r'Rated 8\.5 out of 10')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('describes a whole-number rating without a decimal', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _brew(rating: 9));

    expect(find.bySemanticsLabel(RegExp(r'Rated 9 out of 10')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('hides the bean and rating when there is none', (tester) async {
    await _pump(tester, _brew());

    expect(find.byType(CoffeeBeanIcon), findsNothing);
    expect(find.byType(Text), findsNWidgets(3));
  });

  testWidgets('omits the ratio when dose is zero', (tester) async {
    await _pump(tester, _brew(dose: 0, taste: Taste.sour));

    expect(find.text('Sour'), findsOneWidget);
    expect(find.textContaining('1:'), findsNothing);
  });

  testWidgets('shows no details line when there is no ratio or taste', (
    tester,
  ) async {
    await _pump(tester, _brew(dose: 0));
    expect(find.byType(Text), findsNWidgets(2));
  });

  group('tapping', () {
    testWidgets('calls onTap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BrewCard(brew: _brew(), onTap: () => taps++),
          ),
        ),
      );

      await tester.tap(find.byType(BrewCard));

      expect(taps, 1);
    });

    testWidgets('does nothing without onTap', (tester) async {
      await _pump(tester, _brew());

      await tester.tap(find.byType(BrewCard));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('bean', () {
    Future<void> pumpWith(WidgetTester tester, {String? bean, Taste? taste}) =>
        tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BrewCard(
                brew: _brew(taste: taste, time: 28),
                beanName: bean,
              ),
            ),
          ),
        );

    testWidgets('the bean name becomes the title', (tester) async {
      await pumpWith(tester, bean: 'Guji Natural');

      expect(find.text('Guji Natural'), findsOneWidget);
    });

    testWidgets('then the details say it was an espresso', (tester) async {
      await pumpWith(tester, bean: 'Guji Natural', taste: Taste.balanced);

      expect(find.text('Espresso · 1:2.0 · Balanced'), findsOneWidget);
    });

    testWidgets('without a bean the title stays Espresso', (tester) async {
      await pumpWith(tester, taste: Taste.balanced);

      expect(find.text('Espresso'), findsOneWidget);
      expect(find.text('1:2.0 · Balanced'), findsOneWidget);
    });

    testWidgets('the numbers line is the same either way', (tester) async {
      await pumpWith(tester, bean: 'Guji');

      expect(find.text('18 g in, 36 g out, 28 s'), findsOneWidget);
    });
  });
}
