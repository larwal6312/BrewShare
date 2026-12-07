import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';

import 'helpers/fake_tea_repository.dart';
import 'helpers/fake_pantry_side_store.dart';

import 'package:brewshare/app.dart';
import 'package:brewshare/core/navigation/app_shell.dart';
import 'package:brewshare/features/diary/ui/diary_screen.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_bean_repository.dart';
import 'helpers/fake_brew_repository.dart';

import 'package:brewshare/features/guide/data/guide_progress.dart';

import 'helpers/fake_guide_store.dart';

Widget _app() => ProviderScope(
  overrides: [
    guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
    brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
    teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
    pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
    beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
  ],
  child: const BrewshareApp(),
);

void main() {
  testWidgets('app boots to the diary screen', (tester) async {
    await tester.pumpWidget(_app());
    // The first frames read what was saved, before the app shows.
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(DiaryScreen), findsOneWidget);
  });

  testWidgets('app is titled Brewshare and follows system theme', (
    tester,
  ) async {
    await tester.pumpWidget(_app());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Brewshare');
    expect(app.themeMode, ThemeMode.system);
  });

  testWidgets('starting the app clears out long-deleted brews once', (
    tester,
  ) async {
    final repo = SpyBrewRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(repo),
          teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(repo.purgeCutoffs, hasLength(1));
    final age = DateTime.now().difference(repo.purgeCutoffs.single);
    expect(age.inDays, 30);
  });

  testWidgets('the app still starts if the clean-up fails', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(
            SpyBrewRepository(failOnPurge: true),
          ),
          teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('starting the app also clears out long-deleted beans once', (
    tester,
  ) async {
    final beans = SpyBeanRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
          teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          beanRepositoryProvider.overrideWithValue(beans),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(beans.purgeCutoffs, hasLength(1));
    expect(DateTime.now().difference(beans.purgeCutoffs.single).inDays, 30);
  });

  testWidgets('starting the app also clears out long-deleted teas once', (
    tester,
  ) async {
    final teas = SpyTeaRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          teaRepositoryProvider.overrideWithValue(teas),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(teas.purgeCutoffs, hasLength(1));
    expect(DateTime.now().difference(teas.purgeCutoffs.single).inDays, 30);
  });

  testWidgets('the app still starts if the tea clean-up fails', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          teaRepositoryProvider.overrideWithValue(
            SpyTeaRepository(failOnPurge: true),
          ),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the app still starts if the bean clean-up fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
          teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          beanRepositoryProvider.overrideWithValue(
            SpyBeanRepository(failOnPurge: true),
          ),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'starting the app also removes bags that have been used up for a while',
    (tester) async {
      final beans = FakeBeanRepository(
        [const Bean(id: 'a', name: 'Guji')],
        [
          Bag(
            id: 'old',
            beanId: 'a',
            addedAt: DateTime(2020, 1, 1),
            roastDate: DateTime(2020, 1, 1),
            sizeG: 100,
          ),
        ],
      );
      final brews = FakeBrewRepository([
        Brew(
          id: '1',
          brewedAt: DateTime(2020, 2, 1, 8),
          doseG: 100,
          details: EspressoDetails(yieldG: 36),
          beanId: 'a',
          bagShares: const [BagShare(bagId: 'old', grams: 100)],
        ),
      ]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
            brewRepositoryProvider.overrideWithValue(brews),
            teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
            pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
            beanRepositoryProvider.overrideWithValue(beans),
          ],
          child: const BrewshareApp(),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }

      expect(beans.bags, isEmpty);
      expect(beans.deletedBags.map((b) => b.id), ['old']);
    },
  );

  testWidgets(
    'a used-up bag that is not 30 days old yet is left alone at start',
    (tester) async {
      final beans = FakeBeanRepository(
        [const Bean(id: 'a', name: 'Guji')],
        [
          Bag(
            id: 'recent',
            beanId: 'a',
            addedAt: DateTime.now().subtract(const Duration(days: 5)),
            sizeG: 100,
          ),
        ],
      );
      final brews = FakeBrewRepository([
        Brew(
          id: '1',
          brewedAt: DateTime.now().subtract(const Duration(days: 2)),
          doseG: 100,
          details: EspressoDetails(yieldG: 36),
          beanId: 'a',
          bagShares: const [BagShare(bagId: 'recent', grams: 100)],
        ),
      ]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
            brewRepositoryProvider.overrideWithValue(brews),
            teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
            pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
            beanRepositoryProvider.overrideWithValue(beans),
          ],
          child: const BrewshareApp(),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }

      expect(beans.bags.map((b) => b.id), ['recent']);
    },
  );
}
