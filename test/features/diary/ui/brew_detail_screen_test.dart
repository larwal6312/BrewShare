import 'package:brewshare/features/teas/data/tea_providers.dart';

import '../../../helpers/fake_tea_repository.dart';
import '../../../helpers/fake_bean_repository.dart';

import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/widgets/coffee_bean_icon.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew_repository.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:brewshare/features/diary/ui/brew_detail_screen.dart';
import 'package:brewshare/features/diary/ui/diary_screen.dart';
import 'package:brewshare/features/diary/ui/edit_brew_screen.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:brewshare/features/brews/ui/brew_method_icon.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_brew_repository.dart';

final _now = DateTime(2026, 12, 1, 15);
const _longNote =
    'Washed Ethiopian, rested ten days. Bright citrus up front, then a long '
    'sweet finish like brown sugar. Next time try a slightly finer grind and '
    'see if the acidity rounds out without turning bitter at the end.';

final _full = Brew(
  id: 'full',
  brewedAt: DateTime(2026, 12, 1, 9, 30),
  doseG: 18,
  details: EspressoDetails(
    yieldG: 36,
    shotTimeS: 28,
    pressureBar: 9,
    preinfusionS: 6,
  ),
  grindSetting: '14',
  waterTempC: 93.5,
  rating: 8.5,
  taste: Taste.balanced,
  notes: _longNote,
);

final _minimal = Brew(
  id: 'min',
  brewedAt: DateTime(2026, 12, 1, 8),
  doseG: 18,
  details: EspressoDetails(yieldG: 40),
);

class _FailingDeleteRepository extends FakeBrewRepository {
  _FailingDeleteRepository(super.initial);

  @override
  Future<void> delete(String id) => Future.error(StateError('disk'));
}

/// Opens the app on the Diary so the detail screen sits on a real navigator.
Future<void> _pumpDiary(
  WidgetTester tester,
  BrewRepository repo, {
  FakeBeanRepository? beans,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        brewRepositoryProvider.overrideWithValue(repo),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        beanRepositoryProvider.overrideWithValue(beans ?? FakeBeanRepository()),
        nowProvider.overrideWithValue(() => _now),
      ],
      child: const MaterialApp(home: DiaryScreen()),
    ),
  );
  await tester.pump();
}

Future<void> _pumpDetail(
  WidgetTester tester,
  BrewRepository repo,
  String id, {
  FakeBeanRepository? beans,
  FakeTeaRepository? teas,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        brewRepositoryProvider.overrideWithValue(repo),
        teaRepositoryProvider.overrideWithValue(teas ?? FakeTeaRepository()),
        beanRepositoryProvider.overrideWithValue(beans ?? FakeBeanRepository()),
      ],
      child: MaterialApp(home: BrewDetailScreen(brewId: id)),
    ),
  );
  await tester.pump();
}

Future<void> _openFirstCard(WidgetTester tester) async {
  await tester.tap(find.byType(BrewCard).first);
  await tester.pumpAndSettle();
}

void main() {
  group('showing a brew', () {
    testWidgets('shows every logged value', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([_full]), 'full');

      expect(find.text('Espresso'), findsOneWidget);
      expect(find.text('Dec 1, 2026 · 9:30 AM'), findsOneWidget);
      for (final text in [
        '18 g',
        '36 g',
        '1:2.0',
        '28 s',
        '93.5 °C',
        '14',
        '9 bar',
        '6 s',
        'Balanced',
        '8.5 / 10',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      for (final label in [
        'Dose',
        'Yield',
        'Ratio',
        'Time',
        'Temperature',
        'Grind',
        'Pressure',
        'Pre-infusion',
        'Taste',
        'Rating',
        'Notes',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });

    testWidgets('the title is the method, with its icon', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([_full]), 'full');

      final title = find.byKey(const Key('method-icon'));
      expect(tester.widget<Icon>(title).icon, Icons.coffee);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Espresso'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('an espresso has no pour-over rows', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([_full]), 'full');

      for (final label in ['Water', 'Bloom', 'Bloom time', 'Pours']) {
        expect(find.text(label), findsNothing, reason: label);
      }
    });

    testWidgets('the title says Brew while loading', (tester) async {
      await _pumpDetail(tester, NeverLoadingBrewRepository(), 'x');

      expect(find.text('Brew'), findsOneWidget);
      expect(find.byKey(const Key('method-icon')), findsNothing);
    });

    testWidgets('shows the whole note, not a shortened one', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([_full]), 'full');

      expect(find.text(_longNote), findsOneWidget);
    });

    testWidgets('shows a coffee bean next to the rating', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([_full]), 'full');

      expect(find.byType(CoffeeBeanIcon), findsOneWidget);
    });

    testWidgets('shows only what was logged for a minimal brew', (
      tester,
    ) async {
      await _pumpDetail(tester, FakeBrewRepository([_minimal]), 'min');

      for (final label in ['Dose', 'Yield', 'Ratio']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      for (final label in [
        'Time',
        'Temperature',
        'Grind',
        'Pressure',
        'Pre-infusion',
        'Taste',
        'Rating',
        'Notes',
      ]) {
        expect(find.text(label), findsNothing, reason: label);
      }
      expect(find.byType(CoffeeBeanIcon), findsNothing);
      expect(find.text('1:2.2'), findsOneWidget);
    });

    testWidgets('has no Ratio row when the ratio cannot be worked out', (
      tester,
    ) async {
      final repo = FakeBrewRepository([
        Brew(
          id: 'z',
          brewedAt: _now,
          doseG: 0,
          details: EspressoDetails(yieldG: 36),
        ),
      ]);
      await _pumpDetail(tester, repo, 'z');

      expect(find.text('Ratio'), findsNothing);
    });

    testWidgets('says so when the brew does not exist', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository(), 'missing');

      expect(find.text('This brew no longer exists.'), findsOneWidget);
      expect(find.byKey(const Key('edit-button')), findsNothing);
    });

    testWidgets('shows a spinner while loading', (tester) async {
      await _pumpDetail(tester, NeverLoadingBrewRepository(), 'x');

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows a message when loading fails', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            brewRepositoryProvider.overrideWithValue(FailingBrewRepository()),
            teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
            beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
          ],
          child: const MaterialApp(home: BrewDetailScreen(brewId: 'x')),
        ),
      );
      await tester.pump();

      expect(find.text('Could not load this brew.'), findsOneWidget);
    });

    testWidgets('follows changes made elsewhere', (tester) async {
      final repo = FakeBrewRepository([_minimal]);
      await _pumpDetail(tester, repo, 'min');
      expect(find.text('18 g'), findsOneWidget);

      await repo.update(_minimal.copyWith(doseG: 19));
      await tester.pump();

      expect(find.text('19 g'), findsOneWidget);
      expect(find.text('18 g'), findsNothing);
    });

    testWidgets('says so if the brew is deleted while open', (tester) async {
      final repo = FakeBrewRepository([_minimal]);
      await _pumpDetail(tester, repo, 'min');

      await repo.delete('min');
      await tester.pump();

      expect(find.text('This brew no longer exists.'), findsOneWidget);
    });
  });

  group('opening from the Diary', () {
    testWidgets('tapping a card opens that brew', (tester) async {
      await _pumpDiary(tester, FakeBrewRepository([_full, _minimal]));

      await _openFirstCard(tester); // newest first: _full

      expect(find.byType(BrewDetailScreen), findsOneWidget);
      expect(find.text('Dec 1, 2026 · 9:30 AM'), findsOneWidget);
    });

    testWidgets('back returns to the Diary', (tester) async {
      await _pumpDiary(tester, FakeBrewRepository([_full]));
      await _openFirstCard(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(BrewDetailScreen), findsNothing);
      expect(find.byType(DiaryScreen), findsOneWidget);
    });
  });

  group('editing', () {
    testWidgets('the edit button opens the form filled in', (tester) async {
      await _pumpDiary(tester, FakeBrewRepository([_full]));
      await _openFirstCard(tester);

      await tester.tap(find.byKey(const Key('edit-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditBrewScreen), findsOneWidget);
      expect(find.text('Edit brew'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('dose-field')))
            .controller!
            .text,
        '18',
      );
    });

    testWidgets('saving changes returns to the detail with the new value', (
      tester,
    ) async {
      final repo = FakeBrewRepository([_minimal]);
      await _pumpDiary(tester, repo);
      await _openFirstCard(tester);
      await tester.tap(find.byKey(const Key('edit-button')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('dose-field')), '19');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(EditBrewScreen), findsNothing);
      expect(find.byType(BrewDetailScreen), findsOneWidget);
      expect(find.text('19 g'), findsOneWidget);
      expect(find.text('Changes saved'), findsOneWidget);
      expect(repo.brews.single.doseG, 19);
      expect(repo.brews.single.id, 'min');
    });
  });

  group('deleting', () {
    testWidgets('removes the brew, goes back and offers Undo', (tester) async {
      final repo = FakeBrewRepository([_minimal]);
      await _pumpDiary(tester, repo);
      await _openFirstCard(tester);

      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(BrewDetailScreen), findsNothing);
      expect(find.byType(BrewCard), findsNothing);
      expect(find.text('No brews yet'), findsOneWidget);
      expect(find.text('Brew deleted'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      expect(repo.brews, isEmpty);
    });

    testWidgets('Undo brings the brew back', (tester) async {
      final repo = FakeBrewRepository([_minimal]);
      await _pumpDiary(tester, repo);
      await _openFirstCard(tester);
      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(BrewCard), findsOneWidget);
      expect(find.text('No brews yet'), findsNothing);
      expect(repo.brews.single.id, 'min');
    });

    testWidgets('Undo stays for about 8 seconds, then goes', (tester) async {
      await _pumpDiary(tester, FakeBrewRepository([_minimal]));
      await _openFirstCard(tester);
      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.pump(
        const Duration(milliseconds: 6500),
      ); // ~7 s after delete
      expect(find.text('Undo'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3)); // ~10 s after delete
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('the Undo message goes away on its own', (tester) async {
      await _pumpDiary(tester, FakeBrewRepository([_minimal]));
      await _openFirstCard(tester);
      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(find.text('Brew deleted'), findsNothing);
    });

    testWidgets('Undo shows straight away even if another message is showing', (
      tester,
    ) async {
      final repo = FakeBrewRepository([_minimal]);
      await _pumpDiary(tester, repo);
      final messenger = ScaffoldMessenger.of(
        tester.element(find.byType(DiaryScreen)),
      );
      messenger.showSnackBar(const SnackBar(content: Text('Changes saved')));
      await tester.pump();
      await _openFirstCard(tester);

      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Undo'), findsOneWidget);
      expect(find.text('Brew deleted'), findsOneWidget);
    });

    testWidgets('only the opened brew is deleted', (tester) async {
      final repo = FakeBrewRepository([_full, _minimal]);
      await _pumpDiary(tester, repo);
      await _openFirstCard(tester); // _full

      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(repo.brews.map((b) => b.id), ['min']);
      expect(find.byType(BrewCard), findsOneWidget);
    });

    testWidgets('tells you if deleting fails and keeps the brew', (
      tester,
    ) async {
      final repo = _FailingDeleteRepository([_minimal]);
      await _pumpDiary(tester, repo);
      await _openFirstCard(tester);

      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Could not delete the brew.'), findsOneWidget);
      expect(find.text('Brew deleted'), findsNothing);
      expect(find.byType(BrewCard), findsOneWidget);
    });
  });

  group('bean', () {
    final withBean = _minimal.copyWith(beanId: 'guji');

    testWidgets('shows which bean was used', (tester) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([withBean]),
        'min',
        beans: FakeBeanRepository([
          const Bean(id: 'guji', name: 'Guji Natural'),
        ]),
      );

      await tester.pump();

      expect(find.text('Bean'), findsOneWidget);
      expect(find.text('Guji Natural'), findsOneWidget);
    });

    testWidgets('has no Bean row when none was chosen', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([_minimal]), 'min');

      expect(find.text('Bean'), findsNothing);
    });

    testWidgets('has no Bean row when the bean has been deleted', (
      tester,
    ) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([withBean]),
        'min',
        beans: FakeBeanRepository([const Bean(id: 'other', name: 'Other')]),
      );

      expect(find.text('Bean'), findsNothing);
    });
  });

  group('bags', () {
    const bean = Bean(id: 'guji', name: 'Guji Natural');
    final oldBag = Bag(
      id: 'old',
      beanId: 'guji',
      addedAt: DateTime(2026, 11, 1),
      roastDate: DateTime(2026, 10, 3),
      sizeG: 250,
    );
    final newBag = Bag(
      id: 'new',
      beanId: 'guji',
      addedAt: DateTime(2026, 11, 22),
      roastDate: DateTime(2026, 11, 21),
      sizeG: 340,
    );

    Brew shot(List<BagShare> shares, {double dose = 18}) => Brew(
      id: 's',
      brewedAt: DateTime(2026, 12, 1, 8),
      doseG: dose,
      details: EspressoDetails(yieldG: 36),
      beanId: 'guji',
      bagShares: shares,
    );

    Future<void> open(
      WidgetTester tester,
      Brew brew, {
      List<Bag>? bags,
      FakeBeanRepository? beans,
    }) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([brew]),
        's',
        beans: beans ?? FakeBeanRepository([bean], bags ?? [oldBag, newBag]),
      );
      await tester.pump(); // the bags load a frame after the shot
    }

    testWidgets('a shot from one bag names the bag, without grams', (
      tester,
    ) async {
      await open(tester, shot(const [BagShare(bagId: 'old', grams: 18)]));

      expect(find.text('Bag'), findsOneWidget);
      expect(find.text('Roasted Oct 3, 2026'), findsOneWidget);
      expect(
        find.textContaining(' g'),
        findsNWidgets(2),
        reason: 'only Dose and Yield show grams',
      );
    });

    testWidgets(
      'a shot split across two bags lists both, with grams from each',
      (tester) async {
        await open(
          tester,
          shot(const [
            BagShare(bagId: 'old', grams: 10),
            BagShare(bagId: 'new', grams: 8),
          ]),
        );

        expect(find.text('Bags'), findsOneWidget);
        expect(find.text('Bag'), findsNothing);
        expect(
          find.text('Roasted Oct 3, 2026 · 10 g\nRoasted Nov 21, 2026 · 8 g'),
          findsOneWidget,
        );
      },
    );

    testWidgets('keeps a decimal in the grams', (tester) async {
      await open(
        tester,
        shot(const [
          BagShare(bagId: 'old', grams: 10),
          BagShare(bagId: 'new', grams: 7.5),
        ], dose: 17.5),
      );

      expect(
        find.textContaining('Roasted Nov 21, 2026 · 7.5 g'),
        findsOneWidget,
      );
    });

    testWidgets(
      'a share smaller than the dose says how much came from the bag',
      (tester) async {
        // The bags ran out before the whole dose was covered.
        await open(tester, shot(const [BagShare(bagId: 'old', grams: 10)]));

        expect(find.text('Roasted Oct 3, 2026 · 10 g'), findsOneWidget);
      },
    );

    testWidgets('a bag with no roast date is named by the day it was added', (
      tester,
    ) async {
      final undated = Bag(
        id: 'old',
        beanId: 'guji',
        addedAt: DateTime(2026, 11, 1, 9),
      );

      await open(
        tester,
        shot(const [BagShare(bagId: 'old', grams: 18)]),
        bags: [undated],
      );

      expect(find.text('Added Nov 1, 2026'), findsOneWidget);
    });

    testWidgets('a bag that has been removed is called that', (tester) async {
      await open(
        tester,
        shot(const [BagShare(bagId: 'gone', grams: 18)]),
        bags: [oldBag],
      );

      expect(find.text('Removed bag'), findsOneWidget);
    });

    testWidgets('in a split, only the missing bag is called removed', (
      tester,
    ) async {
      await open(
        tester,
        shot(const [
          BagShare(bagId: 'gone', grams: 10),
          BagShare(bagId: 'new', grams: 8),
        ]),
        bags: [newBag],
      );

      expect(
        find.text('Removed bag · 10 g\nRoasted Nov 21, 2026 · 8 g'),
        findsOneWidget,
      );
    });

    testWidgets('a shot with no shares has no Bag row', (tester) async {
      await open(tester, shot(const []));

      expect(find.text('Bag'), findsNothing);
      expect(find.text('Bags'), findsNothing);
    });

    testWidgets('sits just under the Bean row', (tester) async {
      await open(tester, shot(const [BagShare(bagId: 'old', grams: 18)]));

      final bean = tester.getTopLeft(find.text('Bean')).dy;
      final bag = tester.getTopLeft(find.text('Bag')).dy;
      final dose = tester.getTopLeft(find.text('Dose')).dy;
      expect(bean, lessThan(bag));
      expect(bag, lessThan(dose));
    });

    testWidgets('follows a bag being edited', (tester) async {
      final beans = FakeBeanRepository([bean], [oldBag, newBag]);
      await open(
        tester,
        shot(const [BagShare(bagId: 'old', grams: 18)]),
        beans: beans,
      );
      expect(find.text('Roasted Oct 3, 2026'), findsOneWidget);

      await beans.updateBag(
        Bag(
          id: 'old',
          beanId: 'guji',
          addedAt: oldBag.addedAt,
          roastDate: DateTime(2026, 10, 5),
          sizeG: 250,
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Roasted Oct 5, 2026'), findsOneWidget);
      expect(find.text('Roasted Oct 3, 2026'), findsNothing);
    });
  });

  group('pour-over', () {
    final full = Brew(
      id: 'pour',
      brewedAt: DateTime(2026, 12, 1, 10),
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
      taste: Taste.balanced,
    );

    testWidgets('the title is Pour-over with the funnel icon', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'pour');

      final icon = find.byKey(const Key('method-icon'));
      expect(tester.widget<Icon>(icon).icon, Icons.filter_alt_outlined);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Pour-over'),
        ),
        findsOneWidget,
      );
      expect(find.text('Espresso'), findsNothing);
    });

    testWidgets('shows every pour-over value', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'pour');

      for (final (label, value) in [
        ('Dose', '15 g'),
        ('Water', '250 g'),
        ('Ratio', '1:16.7'),
        ('Time', '3:10'),
        ('Bloom', '45 g'),
        ('Bloom time', '40 s'),
        ('Pours', '3'),
        ('Temperature', '94 °C'),
        ('Grind', '24'),
        ('Taste', 'Balanced'),
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
        expect(find.text(value), findsOneWidget, reason: value);
      }
    });

    testWidgets('has no espresso rows', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'pour');

      for (final label in ['Yield', 'Pressure', 'Pre-infusion']) {
        expect(find.text(label), findsNothing, reason: label);
      }
    });

    testWidgets('a minimal pour-over shows only dose, water and ratio', (
      tester,
    ) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([
          Brew(
            id: 'min',
            brewedAt: _now,
            doseG: 15,
            details: const PourOverDetails(waterG: 250),
          ),
        ]),
        'min',
      );

      for (final label in ['Dose', 'Water', 'Ratio']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      for (final label in [
        'Time',
        'Bloom',
        'Bloom time',
        'Pours',
        'Temperature',
        'Grind',
      ]) {
        expect(find.text(label), findsNothing, reason: label);
      }
    });

    testWidgets('can be edited from its page', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'pour');

      await tester.tap(find.byKey(const Key('edit-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditBrewScreen), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('water-field')))
            .controller!
            .text,
        '250',
      );
    });
  });

  group('drip', () {
    final full = Brew(
      id: 'drip',
      brewedAt: DateTime(2026, 12, 1, 7),
      doseG: 30,
      details: const DripDetails(
        waterG: 500,
        brewTimeS: 330,
        machine: 'Moccamaster',
      ),
      grindSetting: 'medium',
      waterTempC: 93,
      rating: 8,
      taste: Taste.balanced,
    );

    testWidgets('the title is Drip with the coffee maker icon', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'drip');

      final icon = find.byKey(const Key('method-icon'));
      expect(tester.widget<Icon>(icon).icon, Icons.coffee_maker_outlined);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Drip')),
        findsOneWidget,
      );
    });

    testWidgets('shows every drip value', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'drip');

      for (final (label, value) in [
        ('Dose', '30 g'),
        ('Water', '500 g'),
        ('Ratio', '1:16.7'),
        ('Brew time', '5:30'),
        ('Temperature', '93 °C'),
        ('Machine', 'Moccamaster'),
        ('Grind', 'medium'),
        ('Taste', 'Balanced'),
        ('Rating', '8 / 10'),
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
        expect(find.text(value), findsOneWidget, reason: value);
      }
    });

    testWidgets('the machine comes after the temperature', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'drip');

      final temp = tester.getTopLeft(find.text('Temperature')).dy;
      final machine = tester.getTopLeft(find.text('Machine')).dy;
      final grind = tester.getTopLeft(find.text('Grind')).dy;
      expect(machine, greaterThan(temp));
      expect(machine, lessThan(grind));
    });

    testWidgets('shows a coffee bean next to the rating', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'drip');

      expect(find.byType(CoffeeBeanIcon), findsOneWidget);
    });

    testWidgets('has no espresso, pour-over or tea rows', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'drip');

      for (final label in [
        'Yield',
        'Time',
        'Bloom',
        'Bloom time',
        'Pours',
        'Pressure',
        'Pre-infusion',
        'Leaf',
        'Steep',
        'Vessel',
        'Added',
      ]) {
        expect(find.text(label), findsNothing, reason: label);
      }
    });

    testWidgets('a minimal drip brew shows only dose, water and ratio', (
      tester,
    ) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([
          Brew(
            id: 'min',
            brewedAt: _now,
            doseG: 30,
            details: const DripDetails(waterG: 500),
          ),
        ]),
        'min',
      );

      for (final label in ['Dose', 'Water', 'Ratio']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      for (final label in ['Brew time', 'Machine', 'Temperature', 'Grind']) {
        expect(find.text(label), findsNothing, reason: label);
      }
    });

    testWidgets('a brew time under a minute reads as 0:45', (tester) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([
          full.copyWith(details: const DripDetails(waterG: 500, brewTimeS: 45)),
        ]),
        'drip',
      );

      expect(find.text('0:45'), findsOneWidget);
    });

    testWidgets('can be edited from its page, keeping every field', (
      tester,
    ) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'drip');

      await tester.tap(find.byKey(const Key('edit-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditBrewScreen), findsOneWidget);
      String text(String key) =>
          tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;
      expect(text('water-field'), '500');
      expect(text('total-time-field'), '330');
      expect(text('machine-field'), 'Moccamaster');
      expect(text('grind-field'), 'medium');
      expect(text('temp-field'), '93');
    });

    testWidgets('editing the machine shows the new one on the page', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpDetail(tester, FakeBrewRepository([full]), 'drip');
      await tester.tap(find.byKey(const Key('edit-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('machine-field')),
        'Bonavita',
      );
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditBrewScreen), findsNothing);
      expect(find.text('Bonavita'), findsOneWidget);
      expect(find.text('Moccamaster'), findsNothing);
    });
  });

  group('tea', () {
    final full = Brew(
      id: 'cup',
      brewedAt: DateTime(2026, 12, 1, 16),
      doseG: 2.5,
      details: const TeaDetails(
        waterG: 250,
        steepS: 240,
        vessel: Vessel.teapot,
        additions: [TeaAddition.milk, TeaAddition.honey],
      ),
      waterTempC: 95,
      taste: Taste.strong,
      teaId: 'assam',
    );
    final teas = FakeTeaRepository([const Tea(id: 'assam', name: 'Assam')]);

    testWidgets('the title is Tea with the teacup icon', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'cup');

      final icon = find.byKey(const Key('method-icon'));
      expect(
        tester.widget<Icon>(icon).icon,
        Icons.emoji_food_beverage_outlined,
      );
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Tea')),
        findsOneWidget,
      );
    });

    testWidgets('shows every tea value', (tester) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([full]),
        'cup',
        teas: FakeTeaRepository([const Tea(id: 'assam', name: 'Assam')]),
      );
      await tester.pump();

      for (final (label, value) in [
        ('Leaf', '2.5 g'),
        ('Water', '250 ml'),
        ('Ratio', '1:100.0'),
        ('Steep', '4:00'),
        ('Temperature', '95 °C'),
        ('Vessel', 'Teapot'),
        ('Added', 'Milk, honey'),
        ('Taste', 'Strong'),
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
        expect(find.text(value), findsOneWidget, reason: value);
      }
      expect(find.text('Assam'), findsOneWidget);
    });

    testWidgets('the tea row comes first, before the leaf', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'cup', teas: teas);
      await tester.pump();

      expect(
        tester.getTopLeft(find.text('Assam')).dy,
        lessThan(tester.getTopLeft(find.text('Leaf')).dy),
      );
    });

    testWidgets('shows a leaf next to the rating, not a bean', (tester) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([full.copyWith(rating: 7)]),
        'cup',
        teas: teas,
      );
      await tester.pump();

      expect(find.text('7 / 10'), findsOneWidget);
      expect(find.byIcon(Icons.eco), findsOneWidget);
      expect(find.byType(CoffeeBeanIcon), findsNothing);
    });

    testWidgets('has no coffee rows', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'cup', teas: teas);
      await tester.pump();

      for (final label in [
        'Dose',
        'Bean',
        'Grind',
        'Yield',
        'Time',
        'Bloom',
        'Pours',
        'Pressure',
      ]) {
        expect(find.text(label), findsNothing, reason: label);
      }
    });

    testWidgets('a minimal tea shows only leaf, water and ratio', (
      tester,
    ) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([
          Brew(
            id: 'min',
            brewedAt: _now,
            doseG: 3,
            details: const TeaDetails(waterG: 300),
          ),
        ]),
        'min',
      );

      for (final label in ['Leaf', 'Water', 'Ratio']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      for (final label in ['Tea', 'Steep', 'Vessel', 'Added', 'Temperature']) {
        expect(
          find.descendant(
            of: find.byType(ListView),
            matching: find.text(label),
          ),
          findsNothing,
          reason: label,
        );
      }
    });

    testWidgets('has no Tea row when the tea has been deleted', (tester) async {
      await _pumpDetail(
        tester,
        FakeBrewRepository([full]),
        'cup',
        teas: FakeTeaRepository([const Tea(id: 'other', name: 'Other')]),
      );
      await tester.pump();

      expect(
        find.descendant(of: find.byType(ListView), matching: find.text('Tea')),
        findsNothing,
      );
      expect(find.text('Leaf'), findsOneWidget);
    });

    testWidgets('can be edited from its page', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'cup', teas: teas);
      await tester.pump();

      await tester.tap(find.byKey(const Key('edit-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditBrewScreen), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('steep-field')))
            .controller!
            .text,
        '240',
      );
    });
  });

  group('French press and AeroPress', () {
    final press = Brew(
      id: 'press',
      brewedAt: DateTime(2026, 12, 5, 7),
      doseG: 30,
      details: const FrenchPressDetails(waterG: 500, steepS: 240),
      grindSetting: 'coarse',
      waterTempC: 95,
    );
    final aero = Brew(
      id: 'aero',
      brewedAt: DateTime(2026, 12, 5, 8),
      doseG: 15,
      details: const AeroPressDetails(
        waterG: 230,
        brewTimeS: 120,
        inverted: true,
      ),
    );

    testWidgets('shows every French press value', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([press]), 'press');

      expect(
        tester.widget(find.byKey(const Key('method-icon'))),
        isA<FrenchPressIcon>(),
      );
      for (final (label, value) in [
        ('Dose', '30 g'),
        ('Water', '500 g'),
        ('Ratio', '1:16.7'),
        ('Steep', '4:00'),
        ('Temperature', '95 °C'),
        ('Grind', 'coarse'),
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
        expect(find.text(value), findsOneWidget, reason: value);
      }
    });

    testWidgets('shows every AeroPress value', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([aero]), 'aero');

      expect(
        tester.widget(find.byKey(const Key('method-icon'))),
        isA<AeroPressIcon>(),
      );
      for (final (label, value) in [
        ('Dose', '15 g'),
        ('Water', '230 g'),
        ('Brew time', '2:00'),
        ('Method', 'Inverted'),
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
        expect(find.text(value), findsOneWidget, reason: value);
      }
    });

    testWidgets('an upright AeroPress says Standard', (tester) async {
      final upright = aero.copyWith(
        details: const AeroPressDetails(waterG: 230),
      );
      await _pumpDetail(tester, FakeBrewRepository([upright]), 'aero');

      expect(find.text('Standard'), findsOneWidget);
    });
  });

  group('cold brew', () {
    final full = Brew(
      id: 'cold',
      brewedAt: DateTime(2026, 12, 6, 7),
      doseG: 100,
      details: const ColdBrewDetails(
        waterG: 800,
        steepS: 66600,
        concentrate: true,
        dilutionG: 400,
      ),
      grindSetting: 'coarse',
    );

    testWidgets('shows every cold brew value', (tester) async {
      await _pumpDetail(tester, FakeBrewRepository([full]), 'cold');

      expect(
        tester.widget<Icon>(find.byKey(const Key('method-icon'))).icon,
        Icons.ac_unit,
      );
      for (final (label, value) in [
        ('Dose', '100 g'),
        ('Water', '800 g'),
        ('Ratio', '1:8.0'),
        ('Steep', '18.5 h'),
        ('Type', 'Concentrate'),
        ('Dilution', '400 g'),
        ('Grind', 'coarse'),
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
        expect(find.text(value), findsOneWidget, reason: value);
      }
    });

    testWidgets('a ready-to-drink brew has no dilution row', (tester) async {
      final ready = full.copyWith(
        details: const ColdBrewDetails(waterG: 800, steepS: 43200),
      );
      await _pumpDetail(tester, FakeBrewRepository([ready]), 'cold');

      expect(find.text('Ready to drink'), findsOneWidget);
      expect(find.text('Dilution'), findsNothing);
    });
  });
}
