import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:brewshare/features/log/ui/flavor_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<Set<FlavorTag>>> _pump(
  WidgetTester tester, {
  Set<FlavorTag> initial = const {},
  DrinkKind kind = DrinkKind.coffee,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final changes = <Set<FlavorTag>>[];
  var value = initial;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: FlavorSelector(
              kind: kind,
              value: value,
              onChanged: (v) {
                changes.add(v);
                setState(() => value = v);
              },
            ),
          ),
        ),
      ),
    ),
  );
  return changes;
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('flavors-tile')));
  await tester.pumpAndSettle();
}

bool _selected(WidgetTester tester, FlavorTag tag) =>
    tester.widget<FilterChip>(find.byKey(Key('flavor-${tag.name}'))).selected;

void main() {
  testWidgets('starts closed with "Optional"', (tester) async {
    await _pump(tester);

    expect(find.text('Flavors'), findsOneWidget);
    expect(find.text('Optional'), findsOneWidget);
    expect(find.byType(FilterChip), findsNothing);
  });

  testWidgets('opening shows every coffee tag, under its group heading', (
    tester,
  ) async {
    await _pump(tester);

    await _open(tester);

    final coffee = flavorTagsFor(DrinkKind.coffee);
    expect(find.byType(FilterChip), findsNWidgets(coffee.length));
    for (final tag in coffee) {
      expect(find.byKey(Key('flavor-${tag.name}')), findsOneWidget);
    }
    for (final g in flavorGroupsFor(DrinkKind.coffee).keys) {
      expect(find.text(g.label), findsWidgets, reason: g.label);
    }
    expect(find.byKey(const Key('flavor-grassy')), findsNothing);
    expect(find.text('Stone fruit'), findsOneWidget);
  });

  testWidgets('tapping a chip selects it, tapping again removes it', (
    tester,
  ) async {
    final changes = await _pump(tester);
    await _open(tester);

    await tester.tap(find.byKey(const Key('flavor-citrus')));
    await tester.pump();
    expect(_selected(tester, FlavorTag.citrus), isTrue);
    expect(changes.last, {FlavorTag.citrus});

    await tester.tap(find.byKey(const Key('flavor-citrus')));
    await tester.pump();
    expect(_selected(tester, FlavorTag.citrus), isFalse);
    expect(changes.last, isEmpty);
  });

  testWidgets('several tags can be chosen, across groups', (tester) async {
    final changes = await _pump(tester);
    await _open(tester);

    await tester.tap(find.byKey(const Key('flavor-citrus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('flavor-honey')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('flavor-jasmine')));
    await tester.pump();

    expect(changes.last, {
      FlavorTag.citrus,
      FlavorTag.honey,
      FlavorTag.jasmine,
    });
  });

  testWidgets('the summary lists what is chosen, in list order', (
    tester,
  ) async {
    await _pump(tester);
    await _open(tester);

    await tester.tap(find.byKey(const Key('flavor-honey')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('flavor-citrus')));
    await tester.pump();

    expect(find.text('Citrus, Honey'), findsOneWidget);
    expect(find.text('Optional'), findsNothing);
  });

  testWidgets('starts open, with chips picked, when given a choice', (
    tester,
  ) async {
    await _pump(tester, initial: {FlavorTag.berry});

    expect(
      find.byType(FilterChip),
      findsNWidgets(flavorTagsFor(DrinkKind.coffee).length),
    );
    expect(_selected(tester, FlavorTag.berry), isTrue);
    expect(_selected(tester, FlavorTag.citrus), isFalse);
    expect(find.text('Berry'), findsWidgets);
  });

  group('tea', () {
    testWidgets('shows the tea tags under the tea groups', (tester) async {
      await _pump(tester, kind: DrinkKind.tea);
      await _open(tester);

      final tea = flavorTagsFor(DrinkKind.tea);
      expect(find.byType(FilterChip), findsNWidgets(tea.length));
      for (final tag in tea) {
        expect(find.byKey(Key('flavor-${tag.name}')), findsOneWidget);
      }
      expect(find.text('Earthy'), findsWidgets);
      expect(find.text('Umami'), findsOneWidget);
      expect(find.byKey(const Key('flavor-chocolate')), findsNothing);
      expect(find.text('Nutty'), findsOneWidget, reason: 'a tag, not a group');
    });

    testWidgets('the groups come in tea order, vegetal first', (tester) async {
      await _pump(tester, kind: DrinkKind.tea);
      await _open(tester);

      final vegetal = tester.getTopLeft(find.byKey(const Key('flavor-grassy')));
      final floral = tester.getTopLeft(find.byKey(const Key('flavor-orchid')));
      final earthy = tester.getTopLeft(find.byKey(const Key('flavor-umami')));
      expect(vegetal.dy, lessThan(floral.dy));
      expect(floral.dy, lessThan(earthy.dy));
    });

    testWidgets('a shared tag is the same tag for tea', (tester) async {
      final changes = await _pump(tester, kind: DrinkKind.tea);
      await _open(tester);

      await tester.tap(find.byKey(const Key('flavor-honey')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('flavor-grassy')));
      await tester.pump();

      expect(changes.last, {FlavorTag.honey, FlavorTag.grassy});
    });

    testWidgets('the summary follows the tea order', (tester) async {
      await _pump(
        tester,
        kind: DrinkKind.tea,
        initial: {FlavorTag.honey, FlavorTag.grassy},
      );

      // Vegetal comes before sweet for tea, though honey is listed first.
      expect(find.text('Grassy, Honey'), findsOneWidget);
    });

    testWidgets('a chosen tag tea does not offer still shows in the summary', (
      tester,
    ) async {
      await _pump(
        tester,
        kind: DrinkKind.tea,
        initial: {FlavorTag.chocolate, FlavorTag.grassy},
      );

      expect(find.text('Grassy, Chocolate'), findsOneWidget);
      expect(find.byKey(const Key('flavor-chocolate')), findsNothing);
    });
  });
}
