import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';

import '../../helpers/fake_tea_repository.dart';
import '../../helpers/fake_pantry_side_store.dart';

import 'package:brewshare/app.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:brewshare/features/hints/data/hint_dismissals.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';
import 'data/hint_dismissals_test.dart' show FakeStore;
import '../../helpers/method_picker.dart';

import 'package:brewshare/features/guide/data/guide_progress.dart';

import '../../helpers/fake_guide_store.dart';

const _guji = Bean(id: 'guji', name: 'Guji Natural');
const _kenya = Bean(id: 'kenya', name: 'Kenya AA');

Brew _shot(
  String id,
  int day, {
  Taste? taste,
  String? bean = 'guji',
  String? grind,
}) => Brew(
  id: id,
  brewedAt: DateTime(2026, 11, day, 8),
  doseG: 18,
  details: EspressoDetails(yieldG: 36),
  beanId: bean,
  taste: taste,
  grindSetting: grind,
);

Future<FakeBrewRepository> _pumpApp(
  WidgetTester tester,
  List<Brew> shots, {
  FakeStore? store,
}) async {
  tester.view.physicalSize = const Size(1000, 2800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final brews = FakeBrewRepository(shots);
  var next = 0;
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
        brewRepositoryProvider.overrideWithValue(brews),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
        beanRepositoryProvider.overrideWithValue(
          FakeBeanRepository(const [_guji, _kenya]),
        ),
        hintDismissalStoreProvider.overrideWithValue(store ?? FakeStore()),
        nowProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9, 30)),
        idGeneratorProvider.overrideWithValue(() => 'new-${++next}'),
      ],
      child: const BrewshareApp(),
    ),
  );
  await tester.pump();
  await tester.pump();
  return brews;
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

Finder get _hint => find.byKey(const Key('dial-in-hint'));

void main() {
  group('on the Log tab', () {
    testWidgets('shows a hint for the pre-selected bean', (tester) async {
      await _pumpApp(tester, [_shot('a', 1, taste: Taste.sour)]);

      await _openTab(tester, 'Log');

      expect(_hint, findsOneWidget);
      expect(
        find.text('Last shot was sour. Try a finer grind.'),
        findsOneWidget,
      );
    });

    testWidgets('the hint is for espresso: hidden while pour-over is chosen', (
      tester,
    ) async {
      await _pumpApp(tester, [_shot('a', 1, taste: Taste.sour)]);
      await _openTab(tester, 'Log');
      expect(_hint, findsOneWidget);

      await pickMethod(tester, 'pourOver');
      expect(_hint, findsNothing);

      await pickMethod(tester, 'espresso');
      expect(_hint, findsOneWidget);
    });

    testWidgets('a newer pour-over does not change the espresso hint', (
      tester,
    ) async {
      await _pumpApp(tester, [
        _shot('a', 1, taste: Taste.sour),
        Brew(
          id: 'p',
          brewedAt: DateTime(2026, 11, 2, 9),
          doseG: 15,
          details: const PourOverDetails(waterG: 250),
          beanId: 'guji',
          taste: Taste.bitter,
        ),
      ]);
      await _openTab(tester, 'Log');
      // The newest brew is a pour-over, so the form opens on it.
      await pickMethod(tester, 'espresso');

      expect(
        find.text('Last shot was sour. Try a finer grind.'),
        findsOneWidget,
      );
    });

    testWidgets('no hint when the last shots have no taste', (tester) async {
      await _pumpApp(tester, [_shot('a', 1)]);

      await _openTab(tester, 'Log');

      expect(_hint, findsNothing);
    });

    testWidgets('no hint when no bean is chosen', (tester) async {
      await _pumpApp(tester, [_shot('a', 1, taste: Taste.sour, bean: null)]);

      await _openTab(tester, 'Log');

      expect(_hint, findsNothing);
    });

    testWidgets('choosing another bean shows that bean\'s hint', (
      tester,
    ) async {
      await _pumpApp(tester, [
        _shot('a', 1, taste: Taste.sour),
        _shot('b', 2, taste: Taste.bitter, bean: 'kenya'),
      ]);
      await _openTab(tester, 'Log');
      // The bean of the newest shot is pre-selected.
      expect(find.textContaining('Try a coarser grind'), findsOneWidget);

      await tester.tap(find.byKey(const Key('bean-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guji Natural').last);
      await tester.pumpAndSettle();

      expect(find.textContaining('Try a finer grind'), findsOneWidget);
      expect(find.textContaining('Try a coarser grind'), findsNothing);
    });

    testWidgets('choosing None hides the hint', (tester) async {
      await _pumpApp(tester, [_shot('a', 1, taste: Taste.sour)]);
      await _openTab(tester, 'Log');

      await tester.tap(find.byKey(const Key('bean-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('None').last);
      await tester.pumpAndSettle();

      expect(_hint, findsNothing);
    });

    testWidgets('the X hides it and remembers that', (tester) async {
      final store = FakeStore();
      await _pumpApp(tester, [_shot('a', 1, taste: Taste.sour)], store: store);
      await _openTab(tester, 'Log');

      await tester.tap(find.byKey(const Key('hint-dismiss-button')));
      await tester.pumpAndSettle();

      expect(_hint, findsNothing);
      expect(store.saved, {'guji': 'a'});
    });

    testWidgets('a hint hidden before stays hidden after a restart', (
      tester,
    ) async {
      await _pumpApp(tester, [
        _shot('a', 1, taste: Taste.sour),
      ], store: FakeStore({'guji': 'a'}));

      await _openTab(tester, 'Log');
      await tester.pumpAndSettle();

      expect(_hint, findsNothing);
    });

    testWidgets('logging a new tasted shot brings the hint back', (
      tester,
    ) async {
      final store = FakeStore({'guji': 'a'});
      await _pumpApp(tester, [_shot('a', 1, taste: Taste.sour)], store: store);
      await _openTab(tester, 'Log');
      await tester.pumpAndSettle();
      expect(_hint, findsNothing);

      await tester.enterText(find.byKey(const Key('dose-field')), '18');
      await tester.enterText(find.byKey(const Key('yield-field')), '36');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Bitter'));
      await _save(tester);
      await _openTab(tester, 'Log');

      expect(_hint, findsOneWidget);
      expect(find.textContaining('Try a coarser grind'), findsOneWidget);
    });
  });

  group('Repeat and the hint work together', () {
    testWidgets('a tried grind change moves the advice on', (tester) async {
      await _pumpApp(tester, [_shot('a', 1, taste: Taste.sour, grind: '14')]);

      // Repeat the sour shot, go finer, log it, and it's sour again.
      await tester.tap(find.byKey(const Key('repeat-last-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('grind-field')), '12');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Sour'));
      await _save(tester);
      await _openTab(tester, 'Log');

      expect(
        find.text(
          'Still sour. You already tried a finer grind, so try a longer shot.',
        ),
        findsOneWidget,
      );
    });
  });

  group('on a shot page', () {
    Future<void> openShot(WidgetTester tester, int index) async {
      await tester.tap(find.byType(BrewCard).at(index));
      await tester.pumpAndSettle();
    }

    testWidgets('the newest tasted shot of a bean shows the hint', (
      tester,
    ) async {
      await _pumpApp(tester, [
        _shot('b', 2, taste: Taste.bitter),
        _shot('a', 1, taste: Taste.sour),
      ]);

      await openShot(tester, 0);

      expect(find.textContaining('Try a coarser grind'), findsOneWidget);
      expect(
        find.byKey(const Key('hint-dismiss-button')),
        findsNothing,
        reason: 'no close button on the shot page',
      );
    });

    testWidgets('a pour-over page has none: hints are for espresso', (
      tester,
    ) async {
      await _pumpApp(tester, [
        Brew(
          id: 'p',
          brewedAt: DateTime(2026, 11, 3, 8),
          doseG: 15,
          details: const PourOverDetails(waterG: 250),
          beanId: 'guji',
          taste: Taste.sour,
        ),
      ]);

      await openShot(tester, 0);

      expect(_hint, findsNothing);
    });

    testWidgets('an older shot of the same bean has none', (tester) async {
      await _pumpApp(tester, [
        _shot('b', 2, taste: Taste.bitter),
        _shot('a', 1, taste: Taste.sour),
      ]);

      await openShot(tester, 1);

      expect(_hint, findsNothing);
    });

    testWidgets('a shot with no taste or no bean has none', (tester) async {
      await _pumpApp(tester, [
        _shot('c', 3),
        _shot('b', 2, taste: Taste.bitter, bean: null),
      ]);

      await openShot(tester, 0);
      expect(_hint, findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await openShot(tester, 1);
      expect(_hint, findsNothing);
    });

    testWidgets('hiding the Log hint does not hide the one on the shot page', (
      tester,
    ) async {
      await _pumpApp(tester, [
        _shot('a', 1, taste: Taste.sour),
      ], store: FakeStore({'guji': 'a'}));

      await openShot(tester, 0);

      expect(_hint, findsOneWidget);
    });
  });
}
