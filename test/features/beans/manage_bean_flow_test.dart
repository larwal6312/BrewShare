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
import 'package:brewshare/features/beans/ui/bag_tile.dart';
import 'package:brewshare/features/beans/ui/bean_card.dart';
import 'package:brewshare/features/beans/ui/bean_screen.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';

import 'package:brewshare/features/guide/data/guide_progress.dart';

import '../../helpers/fake_guide_store.dart';

void main() {
  setUp(() {});

  Future<void> pumpApp(
    WidgetTester tester, {
    required FakeBeanRepository beans,
    FakeBrewRepository? brews,
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var next = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(
            brews ?? FakeBrewRepository(),
          ),
          teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          beanRepositoryProvider.overrideWithValue(beans),
          nowProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9, 30)),
          idGeneratorProvider.overrideWithValue(() => 'id-${++next}'),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('add, rename, delete and undo a bean', (tester) async {
    final beans = FakeBeanRepository();
    await pumpApp(tester, beans: beans);

    // Add a bean with a typo in the name.
    await openTab(tester, 'Pantry');
    await tester.tap(find.byKey(const Key('add-bean-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name-field')), 'Gujj Natural');
    await tester.enterText(find.byKey(const Key('amount-field')), '250');
    await tester.tap(find.byKey(const Key('save-button')));
    await settle(tester);
    expect(find.text('Gujj Natural'), findsOneWidget);
    expect(find.text('250 g left'), findsOneWidget);

    // Open it: its bag is listed. Fix the name from there.
    await tester.tap(find.byType(BeanCard));
    await tester.pumpAndSettle();
    expect(find.byType(BeanScreen), findsOneWidget);
    expect(find.byType(BagTile), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-bean-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name-field')), 'Guji Natural');
    await tester.tap(find.byKey(const Key('save-button')));
    await settle(tester);
    expect(find.text('Guji Natural'), findsOneWidget, reason: 'the page title');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Guji Natural'), findsOneWidget);
    expect(find.text('Gujj Natural'), findsNothing);
    expect(beans.beans.single.id, 'id-1', reason: 'edited, not duplicated');

    // Delete it, then undo: the bag comes back too.
    await tester.tap(find.byType(BeanCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-bean-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-button')));
    await settle(tester);
    expect(find.text('No beans yet'), findsOneWidget);
    expect(find.text('Bean deleted'), findsOneWidget);

    // Let the message finish sliding in before tapping it.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.byType(BeanCard), findsOneWidget);
    expect(find.text('Guji Natural'), findsOneWidget);
    expect(find.text('250 g left'), findsOneWidget);
  });

  testWidgets('buying more: a new bag is used once the old one runs out', (
    tester,
  ) async {
    // A small first bag, so two shots use it up.
    final beans = FakeBeanRepository(
      [const Bean(id: 'guji', name: 'Guji Natural')],
      [
        Bag(
          id: 'first',
          beanId: 'guji',
          addedAt: DateTime(2026, 11, 1),
          roastDate: DateTime(2026, 10, 3),
          sizeG: 36,
        ),
      ],
    );
    await pumpApp(tester, beans: beans);

    await openTab(tester, 'Pantry');
    expect(find.text('36 g left'), findsOneWidget);

    // Bought more: add a second bag, roasted today.
    await tester.tap(find.byType(BeanCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-bag-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amount-field')), '340');
    await tester.tap(find.byKey(const Key('roast-date-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-button')));
    await settle(tester);

    // Two bags, oldest first, and the old one is still the one in use.
    expect(find.byType(BagTile), findsNWidgets(2));
    expect(find.text('Roasted Oct 3, 2026'), findsOneWidget);
    expect(find.text('Roasted Dec 1, 2026'), findsOneWidget);
    expect(find.byKey(const Key('in-use-label')), findsOneWidget);
    expect(find.text('36 g left'), findsOneWidget);
    expect(find.text('340 g left'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    Future<void> logShot() async {
      await openTab(tester, 'Log');
      await tester.enterText(find.byKey(const Key('dose-field')), '18');
      await tester.enterText(find.byKey(const Key('yield-field')), '36');
      if (find.byKey(const Key('bean-field')).evaluate().isNotEmpty) {
        final shown = tester
            .widget<DropdownButton<String?>>(
              find.byKey(const Key('bean-field')),
            )
            .value;
        if (shown == null) {
          await tester.tap(find.byKey(const Key('bean-field')));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Guji Natural').last);
          await tester.pumpAndSettle();
        }
      }
      await tester.tap(find.byKey(const Key('save-button')));
      await settle(tester);
    }

    // Two 18 g shots use up the first bag.
    await logShot();
    await logShot();
    await openTab(tester, 'Pantry');
    expect(
      find.text('340 g left'),
      findsOneWidget,
      reason: 'the card moved to the new bag',
    );
    expect(find.text('36 g left'), findsNothing);

    // The bean page shows the first bag used up (struck through, with a date
    // it goes) and the second one in use.
    await tester.tap(find.byType(BeanCard));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('used-up-note')), findsOneWidget);
    expect(find.text('Used up. Removed on Dec 31, 2026'), findsOneWidget);
    expect(find.text('340 g left'), findsOneWidget);
    final tiles = tester.widgetList<BagTile>(find.byType(BagTile)).toList();
    expect(tiles.firstWhere((t) => t.bag.id == 'first').isCurrent, isFalse);
    expect(tiles.firstWhere((t) => t.bag.id != 'first').isCurrent, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // The next shot comes out of the new bag.
    await logShot();
    await openTab(tester, 'Pantry');
    expect(find.text('322 g left'), findsOneWidget);
  });

  testWidgets(
    'a shot bigger than the old bag takes the rest from the new one',
    (tester) async {
      // The case that started this: 10 g left in the old bag, 250 g in the new
      // one, and an 18 g shot.
      final beans = FakeBeanRepository(
        [const Bean(id: 'guji', name: 'Guji Natural')],
        [
          Bag(
            id: 'old',
            beanId: 'guji',
            addedAt: DateTime(2026, 11, 1),
            roastDate: DateTime(2026, 10, 3),
            sizeG: 10,
          ),
          Bag(
            id: 'new',
            beanId: 'guji',
            addedAt: DateTime(2026, 11, 22),
            roastDate: DateTime(2026, 11, 21),
            sizeG: 250,
          ),
        ],
      );
      final brews = FakeBrewRepository();
      await pumpApp(tester, beans: beans, brews: brews);

      await openTab(tester, 'Pantry');
      expect(
        find.text('10 g left'),
        findsOneWidget,
        reason: 'the old bag is in use',
      );

      await openTab(tester, 'Log');
      await tester.enterText(find.byKey(const Key('dose-field')), '18');
      await tester.enterText(find.byKey(const Key('yield-field')), '36');
      await tester.tap(find.byKey(const Key('bean-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guji Natural').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('save-button')));
      await settle(tester);

      // One shot, split: 10 g from the old bag and 8 g from the new one.
      expect(brews.brews.single.bagShares.map((s) => (s.bagId, s.grams)), [
        ('old', 10.0),
        ('new', 8.0),
      ]);

      // The card moves on to the new bag, minus the 8 g that spilled over.
      await openTab(tester, 'Pantry');
      expect(find.text('242 g left'), findsOneWidget);
      expect(find.text('All bags used up'), findsNothing);

      // The bean page shows the old bag struck through, the new one in use.
      await tester.tap(find.byType(BeanCard));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('used-up-note')), findsOneWidget);
      expect(find.text('242 g left'), findsOneWidget);
      final tiles = tester.widgetList<BagTile>(find.byType(BagTile)).toList();
      expect(tiles.firstWhere((t) => t.bag.id == 'new').isCurrent, isTrue);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // The shot's page says which bags it came from, and how much from each.
      await openTab(tester, 'Diary');
      await tester.tap(find.byType(BrewCard));
      await tester.pumpAndSettle();
      expect(find.text('Bags'), findsOneWidget);
      expect(
        find.text('Roasted Oct 3, 2026 · 10 g\nRoasted Nov 21, 2026 · 8 g'),
        findsOneWidget,
      );

      // Deleting the shot gives the grams back to both bags.
      await tester.tap(find.byKey(const Key('delete-button')));
      await settle(tester);
      await openTab(tester, 'Pantry');
      expect(
        find.text('10 g left'),
        findsOneWidget,
        reason: 'the old bag is back in use',
      );
    },
  );
}
