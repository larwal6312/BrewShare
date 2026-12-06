import 'package:brewshare/core/widgets/coffee_bean_icon.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:brewshare/features/brews/ui/brew_method_icon.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester,
  Brew brew, {
  String? beanName,
  String? teaName,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: BrewCard(brew: brew, beanName: beanName, teaName: teaName),
    ),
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

  // Changed in brew-methods step 6: the line used to disappear; it now keeps
  // the method icon, which every card shows.
  testWidgets('shows only the method icon when there is no ratio or taste', (
    tester,
  ) async {
    await _pump(tester, _brew(dose: 0));
    expect(find.byType(Text), findsNWidgets(2));
    expect(find.byIcon(Icons.coffee), findsOneWidget);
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

  group('pour-over', () {
    Brew pourOver({int? time, Taste? taste, double dose = 15}) => Brew(
      id: 'p',
      brewedAt: DateTime(2026, 12, 1),
      doseG: dose,
      details: PourOverDetails(waterG: 250, totalTimeS: time),
      taste: taste,
    );

    Future<void> pumpWith(WidgetTester tester, Brew brew, {String? bean}) =>
        tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BrewCard(brew: brew, beanName: bean),
            ),
          ),
        );

    testWidgets('without a bean the title is Pour-over', (tester) async {
      await pumpWith(tester, pourOver());

      expect(find.text('Pour-over'), findsOneWidget);
      expect(find.text('Espresso'), findsNothing);
    });

    testWidgets('shows coffee and water, not in and out', (tester) async {
      await pumpWith(tester, pourOver());

      expect(find.text('15 g coffee, 250 g water'), findsOneWidget);
      expect(find.textContaining('g out'), findsNothing);
    });

    testWidgets('shows the total time in minutes', (tester) async {
      await pumpWith(tester, pourOver(time: 190));

      expect(find.text('15 g coffee, 250 g water, 3:10'), findsOneWidget);
    });

    testWidgets('shows the ratio as dose to water', (tester) async {
      await pumpWith(tester, pourOver(taste: Taste.balanced));

      expect(find.text('1:16.7 · Balanced'), findsOneWidget);
    });

    testWidgets('with a bean the details say it was a pour-over', (
      tester,
    ) async {
      await pumpWith(tester, pourOver(taste: Taste.sour), bean: 'Kenya AA');

      expect(find.text('Kenya AA'), findsOneWidget);
      expect(find.text('Pour-over · 1:16.7 · Sour'), findsOneWidget);
    });

    testWidgets('shows the funnel icon, not the cup', (tester) async {
      await pumpWith(tester, pourOver());

      expect(find.byIcon(Icons.filter_alt_outlined), findsOneWidget);
      expect(find.byIcon(Icons.coffee), findsNothing);
    });
  });

  group('tea', () {
    Brew tea({int? steep, List<TeaAddition> additions = const []}) => Brew(
      id: 't',
      brewedAt: DateTime(2026, 12, 1),
      doseG: 2.5,
      details: TeaDetails(waterG: 250, steepS: steep, additions: additions),
    );

    testWidgets('a tea name becomes the title, and Tea moves down', (
      tester,
    ) async {
      await _pump(tester, tea(), teaName: 'Assam');

      expect(find.text('Assam'), findsOneWidget);
      expect(find.text('Tea · 1:100.0'), findsOneWidget);
    });

    testWidgets('a bean name wins over a tea name', (tester) async {
      await _pump(tester, _brew(), beanName: 'Guji', teaName: 'Assam');

      expect(find.text('Guji'), findsOneWidget);
      expect(find.text('Assam'), findsNothing);
    });

    testWidgets('shows what was added after the numbers', (tester) async {
      await _pump(tester, tea(steep: 240, additions: const [TeaAddition.milk]));

      expect(find.text('2.5 g leaf, 250 ml, 4:00, with milk'), findsOneWidget);
    });

    testWidgets('a rated tea shows a leaf, not a bean', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        Brew(
          id: 't',
          brewedAt: DateTime(2026, 12, 1),
          doseG: 2.5,
          details: const TeaDetails(waterG: 250),
          rating: 8.5,
        ),
      );

      expect(find.byIcon(Icons.eco), findsOneWidget);
      expect(find.byType(CoffeeBeanIcon), findsNothing);
      expect(find.text('8.5'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'Rated 8\.5 out of 10')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('shows additions with no steep time too', (tester) async {
      await _pump(
        tester,
        tea(additions: const [TeaAddition.lemon, TeaAddition.honey]),
      );

      expect(
        find.text('2.5 g leaf, 250 ml, with lemon and honey'),
        findsOneWidget,
      );
    });

    testWidgets('the title is Tea', (tester) async {
      await _pump(tester, tea());

      expect(find.text('Tea'), findsOneWidget);
    });

    testWidgets('shows leaf and water in ml', (tester) async {
      await _pump(tester, tea());

      expect(find.text('2.5 g leaf, 250 ml'), findsOneWidget);
    });

    testWidgets('shows the steep time in minutes', (tester) async {
      await _pump(tester, tea(steep: 180));

      expect(find.text('2.5 g leaf, 250 ml, 3:00'), findsOneWidget);
    });

    testWidgets('shows the ratio and the teacup icon', (tester) async {
      await _pump(tester, tea());

      expect(find.text('1:100.0'), findsOneWidget);
      expect(find.byIcon(Icons.emoji_food_beverage_outlined), findsOneWidget);
    });
  });

  group('drip', () {
    Brew drip({int? brewTimeS, String? machine}) => Brew(
      id: 'd',
      brewedAt: DateTime(2026, 12, 4),
      doseG: 30,
      details: DripDetails(waterG: 500, brewTimeS: brewTimeS, machine: machine),
    );

    testWidgets('shows coffee, water, brew time and the machine', (
      tester,
    ) async {
      await _pump(tester, drip(brewTimeS: 330, machine: 'Moccamaster'));

      expect(find.text('Drip'), findsOneWidget);
      expect(
        find.text('30 g coffee, 500 g water, 5:30 · Moccamaster'),
        findsOneWidget,
      );
      expect(find.text('1:16.7'), findsOneWidget);
      expect(find.byIcon(Icons.coffee_maker_outlined), findsOneWidget);
    });

    testWidgets('leaves out the brew time and machine when not given', (
      tester,
    ) async {
      await _pump(tester, drip());

      expect(find.text('30 g coffee, 500 g water'), findsOneWidget);
    });

    testWidgets('a machine without a brew time', (tester) async {
      await _pump(tester, drip(machine: 'Moccamaster'));

      expect(
        find.text('30 g coffee, 500 g water · Moccamaster'),
        findsOneWidget,
      );
    });

    testWidgets('a rated drip brew shows a bean', (tester) async {
      await _pump(tester, drip().copyWith(rating: 8));

      expect(find.byType(CoffeeBeanIcon), findsOneWidget);
      expect(find.byIcon(Icons.eco), findsNothing);
    });
  });

  group('gongfu', () {
    Brew session(List<Steep> steeps) => Brew(
      id: 'g',
      brewedAt: DateTime(2026, 12, 3),
      doseG: 5,
      details: GongfuDetails(vesselMl: 100, steeps: steeps),
    );

    testWidgets('shows leaf, vessel and how many steeps', (tester) async {
      await _pump(
        tester,
        session(const [Steep(seconds: 10), Steep(seconds: 15)]),
      );

      expect(find.text('Gongfu'), findsOneWidget);
      expect(find.text('5 g leaf, 100 ml, 2 steeps'), findsOneWidget);
      expect(find.text('1:20.0'), findsOneWidget);
      expect(find.byIcon(Icons.rice_bowl_outlined), findsOneWidget);
    });

    testWidgets('one steep is singular', (tester) async {
      await _pump(tester, session(const [Steep(seconds: 10)]));

      expect(find.text('5 g leaf, 100 ml, 1 steep'), findsOneWidget);
    });

    testWidgets('no steeps yet leaves the count out', (tester) async {
      await _pump(tester, session(const []));

      expect(find.text('5 g leaf, 100 ml'), findsOneWidget);
    });

    testWidgets('a rated session shows a leaf', (tester) async {
      await _pump(
        tester,
        session(const [Steep(seconds: 10)]).copyWith(rating: 9),
      );

      expect(find.byIcon(Icons.eco), findsOneWidget);
      expect(find.byType(CoffeeBeanIcon), findsNothing);
    });
  });

  testWidgets('an espresso shows the cup icon', (tester) async {
    await _pump(tester, _brew());

    expect(find.byIcon(Icons.coffee), findsOneWidget);
    expect(find.byIcon(Icons.filter_alt_outlined), findsNothing);
  });

  group('French press and AeroPress', () {
    Brew press({int? steepS}) => Brew(
      id: 'f',
      brewedAt: DateTime(2026, 12, 5),
      doseG: 30,
      details: FrenchPressDetails(waterG: 500, steepS: steepS),
    );
    Brew aero({int? brewTimeS, bool inverted = false}) => Brew(
      id: 'a',
      brewedAt: DateTime(2026, 12, 5),
      doseG: 15,
      details: AeroPressDetails(
        waterG: 230,
        brewTimeS: brewTimeS,
        inverted: inverted,
      ),
    );

    testWidgets('French press shows coffee, water and steep time', (
      tester,
    ) async {
      await _pump(tester, press(steepS: 240));

      expect(find.text('French press'), findsOneWidget);
      expect(find.text('30 g coffee, 500 g water, 4:00'), findsOneWidget);
      expect(find.text('1:16.7'), findsOneWidget);
      expect(find.byType(FrenchPressIcon), findsOneWidget);
    });

    testWidgets('French press leaves out a steep time not given', (
      tester,
    ) async {
      await _pump(tester, press());

      expect(find.text('30 g coffee, 500 g water'), findsOneWidget);
    });

    testWidgets('AeroPress says when it was inverted', (tester) async {
      await _pump(tester, aero(brewTimeS: 120, inverted: true));

      expect(find.text('AeroPress'), findsOneWidget);
      expect(
        find.text('15 g coffee, 230 g water, 2:00, inverted'),
        findsOneWidget,
      );
      expect(find.byType(AeroPressIcon), findsOneWidget);
    });

    testWidgets('AeroPress upright says nothing extra', (tester) async {
      await _pump(tester, aero(brewTimeS: 120));

      expect(find.text('15 g coffee, 230 g water, 2:00'), findsOneWidget);
    });
  });

  group('cold brew', () {
    Brew cold({int? steepS, bool concentrate = false, double? dilutionG}) =>
        Brew(
          id: 'c',
          brewedAt: DateTime(2026, 12, 6),
          doseG: 100,
          details: ColdBrewDetails(
            waterG: 800,
            steepS: steepS,
            concentrate: concentrate,
            dilutionG: dilutionG,
          ),
        );

    testWidgets('shows coffee, water and the steep in hours', (tester) async {
      await _pump(tester, cold(steepS: 57600));

      expect(find.text('Cold brew'), findsOneWidget);
      expect(find.text('100 g coffee, 800 g water, 16 h'), findsOneWidget);
      expect(find.text('1:8.0'), findsOneWidget);
      expect(find.byIcon(Icons.ac_unit), findsOneWidget);
    });

    testWidgets('says concentrate, and what it was diluted with', (
      tester,
    ) async {
      await _pump(
        tester,
        cold(steepS: 43200, concentrate: true, dilutionG: 400),
      );

      expect(
        find.text(
          '100 g coffee, 800 g water, 12 h, concentrate, 400 g to dilute',
        ),
        findsOneWidget,
      );
    });

    testWidgets('leaves out a steep and dilution not given', (tester) async {
      await _pump(tester, cold(concentrate: true));

      expect(
        find.text('100 g coffee, 800 g water, concentrate'),
        findsOneWidget,
      );
    });
  });
}
