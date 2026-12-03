import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';

import '../../helpers/fake_tea_repository.dart';
import '../../helpers/fake_pantry_side_store.dart';

import 'package:brewshare/app.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:brewshare/features/log/data/repeat_request.dart';
import 'package:brewshare/features/log/ui/brew_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';

final _source = Brew(
  id: 'source',
  brewedAt: DateTime(2026, 11, 30, 7, 15),
  doseG: 18,
  details: EspressoDetails(
    yieldG: 36.5,
    shotTimeS: 28,
    pressureBar: 9,
    preinfusionS: 6,
  ),
  grindSetting: '14',
  waterTempC: 93,
  rating: 8.5,
  taste: Taste.sour,
  notes: 'Bright, sharp',
  beanId: 'guji',
  bagShares: const [BagShare(bagId: 'bag', grams: 18)],
);

const _guji = Bean(id: 'guji', name: 'Guji Natural');
const _kenya = Bean(id: 'kenya', name: 'Kenya AA');

Bag _bag(String beanId, String id) => Bag(
  id: id,
  beanId: beanId,
  addedAt: DateTime(2026, 11, 1),
  roastDate: DateTime(2026, 10, 3),
  sizeG: 250,
);

class _Harness {
  _Harness(this.brews, this.beans);
  final FakeBrewRepository brews;
  final FakeBeanRepository beans;
}

Future<_Harness> _pumpApp(
  WidgetTester tester, {
  List<Brew>? shots,
  List<Bean> beans = const [_guji, _kenya],
}) async {
  tester.view.physicalSize = const Size(1000, 2800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final brews = FakeBrewRepository(shots ?? [_source]);
  final beanRepo = FakeBeanRepository(beans, [
    for (final b in beans) _bag(b.id, 'bag-${b.id}'),
  ]);
  var next = 0;
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        brewRepositoryProvider.overrideWithValue(brews),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
        beanRepositoryProvider.overrideWithValue(beanRepo),
        nowProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9, 30)),
        idGeneratorProvider.overrideWithValue(() => 'new-${++next}'),
      ],
      child: const BrewshareApp(),
    ),
  );
  await tester.pump();
  await tester.pump();
  return _Harness(brews, beanRepo);
}

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

Future<void> _repeatLast(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('repeat-last-button')));
  await tester.pumpAndSettle();
}

bool _isMethodChip(ChoiceChip chip) => switch (chip.key) {
  ValueKey<String>(:final value) => value.startsWith('method-'),
  _ => false,
};

void main() {
  group('from the Diary', () {
    testWidgets('Repeat last opens the Log tab with the recipe filled in', (
      tester,
    ) async {
      await _pumpApp(tester);

      await _repeatLast(tester);

      expect(find.byType(BrewForm), findsOneWidget);
      expect(_text(tester, 'dose-field'), '18');
      expect(_text(tester, 'yield-field'), '36.5');
      expect(_text(tester, 'temp-field'), '93');
      expect(_text(tester, 'grind-field'), '14');
      expect(_text(tester, 'time-field'), '28');
      expect(find.byKey(const Key('repeat-banner')), findsOneWidget);
      expect(find.text('Guji Natural'), findsOneWidget, reason: 'the bean');
    });

    testWidgets('leaves how it tasted blank: taste, rating and notes', (
      tester,
    ) async {
      await _pumpApp(tester);

      await _repeatLast(tester);

      expect(_text(tester, 'notes-field'), isEmpty);
      expect(
        tester
            .widgetList<ChoiceChip>(find.byType(ChoiceChip))
            // The method chips always have one chosen; this is about taste.
            .where((c) => c.selected && !_isMethodChip(c)),
        isEmpty,
      );
      expect(find.text('8.5'), findsNothing);
    });

    testWidgets('repeats the newest shot, not an older one', (tester) async {
      final older = _source.copyWith(
        id: 'older',
        brewedAt: DateTime(2026, 11, 1),
        doseG: 20,
      );
      await _pumpApp(tester, shots: [_source, older]);

      await _repeatLast(tester);

      expect(_text(tester, 'dose-field'), '18');
    });

    testWidgets('no button when there are no shots', (tester) async {
      await _pumpApp(tester, shots: []);

      expect(find.byKey(const Key('repeat-last-button')), findsNothing);
    });

    testWidgets('saving stores a new shot that remembers its original', (
      tester,
    ) async {
      final h = await _pumpApp(tester);
      await _repeatLast(tester);

      await _save(tester);

      expect(h.brews.brews, hasLength(2));
      final saved = h.brews.brews.firstWhere((b) => b.id != 'source');
      expect(saved.basedOnBrewId, 'source');
      expect(saved.doseG, 18);
      expect(saved.espresso!.yieldG, 36.5);
      expect(saved.beanId, 'guji');
      expect(
        saved.espresso!.pressureBar,
        9,
        reason: 'carried over, not on the form',
      );
      expect(saved.espresso!.preinfusionS, 6);
      expect(saved.rating, isNull);
      expect(saved.taste, isNull);
      expect(saved.notes, isNull);
      expect(h.brews.brews.firstWhere((b) => b.id == 'source'), _source);
    });

    testWidgets('after saving, the next new shot is not a repeat', (
      tester,
    ) async {
      final h = await _pumpApp(tester);
      await _repeatLast(tester);
      await _save(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Log'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('repeat-banner')), findsNothing);
      await tester.enterText(find.byKey(const Key('dose-field')), '19');
      await tester.enterText(find.byKey(const Key('yield-field')), '38');
      await _save(tester);

      final latest = h.brews.brews.firstWhere(
        (b) => b.doseG == 19 && b.espresso!.yieldG == 38,
      );
      expect(latest.basedOnBrewId, isNull);
    });
  });

  group('from a shot page', () {
    testWidgets('Repeat this brew opens the Log tab filled in', (tester) async {
      final older = _source.copyWith(
        id: 'older',
        brewedAt: DateTime(2026, 11, 1),
        doseG: 20,
        details: _source.espresso!.copyWith(yieldG: 40),
      );
      await _pumpApp(tester, shots: [_source, older]);

      await tester.tap(find.byType(BrewCard).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('repeat-button')));
      await tester.pumpAndSettle();

      expect(find.byType(BrewForm), findsOneWidget);
      expect(_text(tester, 'dose-field'), '20');
      expect(_text(tester, 'yield-field'), '40');
      expect(find.byKey(const Key('repeat-banner')), findsOneWidget);
    });

    testWidgets('the shot page is closed, so Diary is clean when you return', (
      tester,
    ) async {
      await _pumpApp(tester);
      await tester.tap(find.byType(BrewCard));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('repeat-button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Diary'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('repeat-last-button')), findsOneWidget);
      expect(find.text('Repeat this brew'), findsNothing);
    });
  });

  group('changing one thing', () {
    testWidgets('a field you change says what it was', (tester) async {
      await _pumpApp(tester);
      await _repeatLast(tester);
      expect(find.textContaining('Was '), findsNothing, reason: 'nothing yet');

      await tester.enterText(find.byKey(const Key('grind-field')), '12');
      await tester.pump();

      expect(find.text('Was 14'), findsOneWidget);
    });

    testWidgets('each field reports its own old value', (tester) async {
      await _pumpApp(tester);
      await _repeatLast(tester);

      await tester.enterText(find.byKey(const Key('dose-field')), '19');
      await tester.enterText(find.byKey(const Key('yield-field')), '40');
      await tester.enterText(find.byKey(const Key('temp-field')), '94');
      await tester.enterText(find.byKey(const Key('time-field')), '30');
      await tester.pump();

      expect(find.text('Was 18'), findsOneWidget);
      expect(find.text('Was 36.5'), findsOneWidget);
      expect(find.text('Was 93'), findsOneWidget);
      expect(find.text('Was 28'), findsOneWidget);
    });

    testWidgets('changing it back removes the note', (tester) async {
      await _pumpApp(tester);
      await _repeatLast(tester);
      await tester.enterText(find.byKey(const Key('grind-field')), '12');
      await tester.pump();
      expect(find.text('Was 14'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('grind-field')), '14');
      await tester.pump();

      expect(find.textContaining('Was '), findsNothing);
    });

    testWidgets('a field that was empty says "not set"', (tester) async {
      await _pumpApp(
        tester,
        shots: [_source.copyWith(id: 'source2').copyWith()]
          ..clear()
          ..add(
            Brew(
              id: 'source',
              brewedAt: DateTime(2026, 11, 30),
              doseG: 18,
              details: EspressoDetails(yieldG: 36),
              beanId: 'guji',
            ),
          ),
      );
      await _repeatLast(tester);

      await tester.enterText(find.byKey(const Key('grind-field')), '12');
      await tester.pump();

      expect(find.text('Was not set'), findsOneWidget);
    });

    testWidgets('a different bean says which it was', (tester) async {
      await _pumpApp(tester);
      await _repeatLast(tester);

      await tester.tap(find.byKey(const Key('bean-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kenya AA').last);
      await tester.pumpAndSettle();

      expect(find.text('Was Guji Natural'), findsOneWidget);
    });

    testWidgets('the changed value is what gets saved', (tester) async {
      final h = await _pumpApp(tester);
      await _repeatLast(tester);
      await tester.enterText(find.byKey(const Key('grind-field')), '12');

      await _save(tester);

      final saved = h.brews.brews.firstWhere((b) => b.id != 'source');
      expect(saved.grindSetting, '12');
      expect(saved.basedOnBrewId, 'source');
    });
  });

  group('start fresh', () {
    testWidgets('clears the form and the banner', (tester) async {
      await _pumpApp(tester);
      await _repeatLast(tester);

      await tester.tap(find.byKey(const Key('start-fresh-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('repeat-banner')), findsNothing);
      expect(_text(tester, 'dose-field'), isEmpty);
      expect(_text(tester, 'grind-field'), isEmpty);
    });

    testWidgets('a shot saved after starting fresh is not a repeat', (
      tester,
    ) async {
      final h = await _pumpApp(tester);
      await _repeatLast(tester);
      await tester.tap(find.byKey(const Key('start-fresh-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('dose-field')), '17');
      await tester.enterText(find.byKey(const Key('yield-field')), '34');

      await _save(tester);

      final saved = h.brews.brews.firstWhere((b) => b.id != 'source');
      expect(saved.basedOnBrewId, isNull);
    });
  });

  group('edge cases', () {
    testWidgets('a deleted bean is not selected', (tester) async {
      await _pumpApp(tester, beans: const [_kenya]);

      await _repeatLast(tester);

      expect(find.text('Guji Natural'), findsNothing);
      expect(find.text('None'), findsOneWidget);
    });

    testWidgets('the request is used up once the form has taken it', (
      tester,
    ) async {
      await _pumpApp(tester);

      await _repeatLast(tester);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(BrewForm)),
      );
      expect(container.read(repeatRequestProvider), isNull);
    });

    testWidgets('repeating twice replaces the first', (tester) async {
      final older = _source.copyWith(
        id: 'older',
        brewedAt: DateTime(2026, 11, 1),
        doseG: 20,
      );
      await _pumpApp(tester, shots: [_source, older]);
      await _repeatLast(tester);
      expect(_text(tester, 'dose-field'), '18');

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Diary'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BrewCard).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('repeat-button')));
      await tester.pumpAndSettle();

      expect(_text(tester, 'dose-field'), '20');
    });

    testWidgets('editing an existing shot is not affected', (tester) async {
      await _pumpApp(tester);
      await tester.tap(find.byType(BrewCard));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('repeat-banner')), findsNothing);
      expect(_text(tester, 'notes-field'), 'Bright, sharp');
    });
  });

  group('a pour-over', () {
    final pourOver = Brew(
      id: 'pour',
      brewedAt: DateTime(2026, 11, 30, 9),
      doseG: 15,
      details: const PourOverDetails(
        waterG: 250,
        bloomWaterG: 45,
        bloomS: 40,
        pours: 3,
        totalTimeS: 190,
      ),
      grindSetting: '24',
      waterTempC: 94,
      rating: 7,
      taste: Taste.balanced,
      notes: 'Floral',
      beanId: 'kenya',
    );

    bool selected(WidgetTester tester, String method) =>
        tester.widget<ChoiceChip>(find.byKey(Key('method-$method'))).selected;

    testWidgets('Repeat last switches the Log tab to pour-over, filled in', (
      tester,
    ) async {
      await _pumpApp(tester, shots: [_source, pourOver]);

      await _repeatLast(tester);

      expect(find.byType(BrewForm), findsOneWidget);
      expect(selected(tester, 'pourOver'), isTrue);
      expect(_text(tester, 'dose-field'), '15');
      expect(_text(tester, 'water-field'), '250');
      expect(_text(tester, 'bloom-water-field'), '45');
      expect(_text(tester, 'bloom-time-field'), '40');
      expect(_text(tester, 'pours-field'), '3');
      expect(_text(tester, 'total-time-field'), '190');
      expect(_text(tester, 'temp-field'), '94');
      expect(_text(tester, 'grind-field'), '24');
      expect(_text(tester, 'notes-field'), isEmpty, reason: 'how it tasted');
      expect(find.text('Kenya AA'), findsOneWidget, reason: 'the bean');
      expect(find.byKey(const Key('shot-timer')), findsNothing);
    });

    testWidgets('Repeat last on a newer shot goes back to espresso', (
      tester,
    ) async {
      final newerShot = _source.copyWith(
        id: 'newer',
        brewedAt: DateTime(2026, 11, 30, 10),
      );
      await _pumpApp(tester, shots: [pourOver, newerShot]);

      await _repeatLast(tester);

      expect(selected(tester, 'espresso'), isTrue);
      expect(_text(tester, 'yield-field'), '36.5');
    });

    testWidgets('repeating a shot clears pour-over values typed before', (
      tester,
    ) async {
      await _pumpApp(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Log'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('method-pourOver')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('water-field')), '400');

      ProviderScope.containerOf(tester.element(find.byType(BrewForm)))
          .read(repeatRequestProvider.notifier)
          .request(_source);
      await tester.pumpAndSettle();

      expect(selected(tester, 'espresso'), isTrue);
      await tester.tap(find.byKey(const Key('method-pourOver')));
      await tester.pumpAndSettle();
      expect(_text(tester, 'water-field'), isEmpty);
    });

    testWidgets('changed pour-over fields say what they were', (tester) async {
      await _pumpApp(tester, shots: [pourOver]);
      await _repeatLast(tester);
      expect(find.textContaining('Was '), findsNothing, reason: 'nothing yet');

      await tester.enterText(find.byKey(const Key('water-field')), '260');
      await tester.enterText(find.byKey(const Key('bloom-water-field')), '50');
      await tester.enterText(find.byKey(const Key('bloom-time-field')), '45');
      await tester.enterText(find.byKey(const Key('pours-field')), '4');
      await tester.enterText(find.byKey(const Key('total-time-field')), '200');
      await tester.pump();

      for (final was in ['Was 250', 'Was 45', 'Was 40', 'Was 3', 'Was 190']) {
        expect(find.text(was), findsOneWidget, reason: was);
      }
    });

    testWidgets('a cleared pour-over field says it was set', (tester) async {
      await _pumpApp(tester, shots: [pourOver]);
      await _repeatLast(tester);

      await tester.enterText(find.byKey(const Key('pours-field')), '');
      await tester.pump();

      expect(find.text('Was 3'), findsOneWidget);
    });

    testWidgets('saving stores a pour-over that remembers its original', (
      tester,
    ) async {
      final harness = await _pumpApp(tester, shots: [pourOver]);
      await _repeatLast(tester);

      await tester.enterText(find.byKey(const Key('water-field')), '260');
      await _save(tester);

      final saved = harness.brews.brews.firstWhere((b) => b.id != 'pour');
      expect(saved.basedOnBrewId, 'pour');
      expect(
        saved.details,
        const PourOverDetails(
          waterG: 260,
          bloomWaterG: 45,
          bloomS: 40,
          pours: 3,
          totalTimeS: 190,
        ),
      );
      expect(saved.beanId, 'kenya');
      expect(saved.taste, isNull);
    });
  });
}
