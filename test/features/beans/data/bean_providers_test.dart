import '../../../helpers/fake_brew_repository.dart';

import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/database/app_database.dart';
import 'package:brewshare/core/database/database_providers.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/data/drift_bean_repository.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/shares.dart';

void main() {
  test(
    'beanRepositoryProvider uses the drift repository on the app database',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      expect(
        container.read(beanRepositoryProvider),
        isA<DriftBeanRepository>(),
      );
    },
  );

  test('beansProvider exposes the repository list', () async {
    final container = ProviderContainer(
      overrides: [
        beanRepositoryProvider.overrideWithValue(
          FakeBeanRepository([const Bean(id: 'a', name: 'Guji')]),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(beansProvider, (_, _) {});

    final list = await container.read(beansProvider.future);

    expect(list.map((b) => b.name), ['Guji']);
  });

  test('beansProvider follows changes in the repository', () async {
    final repo = FakeBeanRepository();
    final container = ProviderContainer(
      overrides: [beanRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    container.listen(beansProvider, (_, _) {});
    expect(await container.read(beansProvider.future), isEmpty);

    await repo.add(
      const Bean(id: 'x', name: 'New'),
      Bag(id: 'gx', beanId: 'x', addedAt: DateTime(2026, 12, 1)),
    );
    await pumpEventQueue();

    expect(container.read(beansProvider).value?.map((b) => b.id), ['x']);
  });

  group('beanCleanupProvider', () {
    final now = DateTime(2026, 12, 31, 12);

    ProviderContainer containerFor(SpyBeanRepository repo) {
      final container = ProviderContainer(
        overrides: [
          beanRepositoryProvider.overrideWithValue(repo),
          nowProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('purges beans deleted more than 30 days before now', () async {
      final repo = SpyBeanRepository(purgeResult: 2);
      final container = containerFor(repo);

      final removed = await container.read(beanCleanupProvider.future);

      expect(removed, 2);
      expect(repo.purgeCutoffs, [now.subtract(const Duration(days: 30))]);
    });

    test('runs only once however often it is read', () async {
      final repo = SpyBeanRepository();
      final container = containerFor(repo);

      await container.read(beanCleanupProvider.future);
      await container.read(beanCleanupProvider.future);
      container.read(beanCleanupProvider);

      expect(repo.purgeCutoffs, hasLength(1));
    });

    test(
      'a failing clean-up is swallowed and reports nothing removed',
      () async {
        final container = containerFor(SpyBeanRepository(failOnPurge: true));

        expect(await container.read(beanCleanupProvider.future), 0);
        expect(container.read(beanCleanupProvider).hasError, isFalse);
      },
    );
  });

  group('values worked out from the shots and beans', () {
    Brew shot(
      String id, {
      String? bean,
      String? bag,
      double dose = 18,
      DateTime? at,
    }) => Brew(
      id: id,
      brewedAt: at ?? DateTime(2026, 12, 1, 8),
      doseG: dose,
      details: EspressoDetails(yieldG: 36),
      beanId: bean,
      bagShares: wholeFrom(bag, dose),
    );

    ProviderContainer containerFor({
      FakeBrewRepository? brews,
      FakeBeanRepository? beans,
    }) {
      final container = ProviderContainer(
        overrides: [
          brewRepositoryProvider.overrideWithValue(
            brews ?? FakeBrewRepository(),
          ),
          beanRepositoryProvider.overrideWithValue(
            beans ?? FakeBeanRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    group('bagUsageProvider', () {
      test('is empty before anything is logged', () async {
        final container = containerFor();
        container.listen(brewsProvider, (_, _) {});
        await container.read(brewsProvider.future);

        expect(container.read(bagUsageProvider), isEmpty);
      });

      test('adds up the doses per bag', () async {
        final container = containerFor(
          brews: FakeBrewRepository([
            shot('1', bag: 'a', dose: 18),
            shot('2', bag: 'a', dose: 17),
            shot('3', bag: 'b', dose: 20),
            shot('4'),
          ]),
        );
        container.listen(brewsProvider, (_, _) {});
        await container.read(brewsProvider.future);

        expect(container.read(bagUsageProvider), {'a': 35, 'b': 20});
      });

      test('follows an edit, a delete and an undo straight away', () async {
        final repo = FakeBrewRepository([shot('1', bag: 'a', dose: 18)]);
        final container = containerFor(brews: repo);
        container.listen(brewsProvider, (_, _) {});
        container.listen(bagUsageProvider, (_, _) {});
        await container.read(brewsProvider.future);
        expect(container.read(bagUsageProvider)['a'], 18);

        await repo.update(shot('1', bag: 'a', dose: 20));
        await pumpEventQueue();
        expect(container.read(bagUsageProvider)['a'], 20);

        await repo.delete('1');
        await pumpEventQueue();
        expect(container.read(bagUsageProvider), isEmpty);

        await repo.restore('1');
        await pumpEventQueue();
        expect(container.read(bagUsageProvider)['a'], 20);
      });
    });

    group('bagsProvider', () {
      test('lists every bag', () async {
        final container = containerFor(
          beans: FakeBeanRepository(
            [const Bean(id: 'a', name: 'Guji')],
            [
              Bag(id: 'g1', beanId: 'a', addedAt: DateTime(2026, 11, 1)),
              Bag(id: 'g2', beanId: 'a', addedAt: DateTime(2026, 12, 1)),
            ],
          ),
        );
        container.listen(bagsProvider, (_, _) {});

        final bags = await container.read(bagsProvider.future);

        expect(bags.map((b) => b.id), ['g1', 'g2']);
      });

      test('follows a new bag', () async {
        final repo = FakeBeanRepository([const Bean(id: 'a', name: 'Guji')]);
        final container = containerFor(beans: repo);
        container.listen(bagsProvider, (_, _) {});
        await container.read(bagsProvider.future);

        await repo.addBag(
          Bag(id: 'g1', beanId: 'a', addedAt: DateTime(2026, 12, 1)),
        );
        await pumpEventQueue();

        expect(container.read(bagsProvider).value?.map((b) => b.id), ['g1']);
      });
    });

    group('currentBagsProvider', () {
      Bag bag(String id, String bean, DateTime roast, {double size = 250}) =>
          Bag(
            id: id,
            beanId: bean,
            addedAt: DateTime(2026, 12, 1),
            roastDate: roast,
            sizeG: size,
          );

      Future<ProviderContainer> ready({
        required List<Bag> bags,
        List<Brew> shots = const [],
      }) async {
        final container = containerFor(
          beans: FakeBeanRepository([
            const Bean(id: 'a', name: 'Guji'),
            const Bean(id: 'b', name: 'Kenya'),
          ], bags),
          brews: FakeBrewRepository(shots),
        );
        container.listen(bagsProvider, (_, _) {});
        container.listen(brewsProvider, (_, _) {});
        container.listen(currentBagsProvider, (_, _) {});
        await container.read(bagsProvider.future);
        await container.read(brewsProvider.future);
        return container;
      }

      test('is the oldest bag of each bean', () async {
        final container = await ready(
          bags: [
            bag('new', 'a', DateTime(2026, 11, 28)),
            bag('old', 'a', DateTime(2026, 10, 3)),
            bag('k', 'b', DateTime(2026, 11, 1)),
          ],
        );

        final current = container.read(currentBagsProvider);

        expect(current['a']!.id, 'old');
        expect(current['b']!.id, 'k');
      });

      test('moves to the next bag once the oldest is used up', () async {
        final container = await ready(
          bags: [
            bag('old', 'a', DateTime(2026, 10, 3)),
            bag('new', 'a', DateTime(2026, 11, 28)),
          ],
          shots: [shot('1', bean: 'a', bag: 'old', dose: 250)],
        );

        expect(container.read(currentBagsProvider)['a']!.id, 'new');
      });

      test('has no entry for a bean with no bags', () async {
        final container = await ready(
          bags: [bag('k', 'b', DateTime(2026, 11, 1))],
        );

        expect(container.read(currentBagsProvider).containsKey('a'), isFalse);
      });

      test('changes as shots are deleted and brought back', () async {
        final repo = FakeBrewRepository([
          shot('1', bean: 'a', bag: 'old', dose: 250),
        ]);
        final container = ProviderContainer(
          overrides: [
            brewRepositoryProvider.overrideWithValue(repo),
            beanRepositoryProvider.overrideWithValue(
              FakeBeanRepository(
                [const Bean(id: 'a', name: 'Guji')],
                [
                  bag('old', 'a', DateTime(2026, 10, 3)),
                  bag('new', 'a', DateTime(2026, 11, 28)),
                ],
              ),
            ),
          ],
        );
        addTearDown(container.dispose);
        container.listen(bagsProvider, (_, _) {});
        container.listen(brewsProvider, (_, _) {});
        container.listen(currentBagsProvider, (_, _) {});
        await container.read(bagsProvider.future);
        await container.read(brewsProvider.future);
        expect(container.read(currentBagsProvider)['a']!.id, 'new');

        await repo.delete('1');
        await pumpEventQueue();
        expect(container.read(currentBagsProvider)['a']!.id, 'old');

        await repo.restore('1');
        await pumpEventQueue();
        expect(container.read(currentBagsProvider)['a']!.id, 'new');
      });
    });

    group('beanNamesProvider', () {
      test('maps ids to names', () async {
        final container = containerFor(
          beans: FakeBeanRepository([
            const Bean(id: 'a', name: 'Guji'),
            const Bean(id: 'b', name: 'Kenya'),
          ]),
        );
        container.listen(beansProvider, (_, _) {});
        await container.read(beansProvider.future);

        expect(container.read(beanNamesProvider), {'a': 'Guji', 'b': 'Kenya'});
      });

      test('a deleted bean is missing', () async {
        final repo = FakeBeanRepository([const Bean(id: 'a', name: 'Guji')]);
        final container = containerFor(beans: repo);
        container.listen(beansProvider, (_, _) {});
        container.listen(beanNamesProvider, (_, _) {});
        await container.read(beansProvider.future);

        await repo.delete('a');
        await pumpEventQueue();

        expect(container.read(beanNamesProvider), isEmpty);
      });
    });

    group('lastUsedBeanIdProvider', () {
      test('is the bean of the most recent shot', () async {
        final container = containerFor(
          brews: FakeBrewRepository([
            shot('old', bean: 'a', at: DateTime(2026, 11, 28)),
            shot('new', bean: 'b', at: DateTime(2026, 12, 1)),
          ]),
          beans: FakeBeanRepository([
            const Bean(id: 'a', name: 'Guji'),
            const Bean(id: 'b', name: 'Kenya'),
          ]),
        );
        container.listen(brewsProvider, (_, _) {});
        container.listen(beansProvider, (_, _) {});
        await container.read(brewsProvider.future);
        await container.read(beansProvider.future);

        expect(container.read(lastUsedBeanIdProvider), 'b');
      });

      test('is null when that bean has been deleted', () async {
        final container = containerFor(
          brews: FakeBrewRepository([shot('1', bean: 'gone')]),
          beans: FakeBeanRepository([const Bean(id: 'a', name: 'Guji')]),
        );
        container.listen(brewsProvider, (_, _) {});
        container.listen(beansProvider, (_, _) {});
        await container.read(brewsProvider.future);
        await container.read(beansProvider.future);

        expect(container.read(lastUsedBeanIdProvider), isNull);
      });

      test('is null with nothing logged', () async {
        final container = containerFor();
        container.listen(brewsProvider, (_, _) {});
        await container.read(brewsProvider.future);

        expect(container.read(lastUsedBeanIdProvider), isNull);
      });
    });
  });

  group('bags that are used up', () {
    final now = DateTime(2026, 12, 20, 9);

    Bag bag(String id, DateTime roast, {double? size = 100}) => Bag(
      id: id,
      beanId: 'a',
      addedAt: DateTime(2026, 11, 1),
      roastDate: roast,
      sizeG: size,
    );

    Brew shot(String id, String bagId, double dose, DateTime at) => Brew(
      id: id,
      brewedAt: at,
      doseG: dose,
      details: EspressoDetails(yieldG: 36),
      beanId: 'a',
      bagShares: wholeFrom(bagId, dose),
    );

    Future<ProviderContainer> ready({
      required List<Bag> bags,
      List<Brew> shots = const [],
      FakeBeanRepository? beans,
      FakeBrewRepository? brews,
    }) async {
      final container = ProviderContainer(
        overrides: [
          beanRepositoryProvider.overrideWithValue(
            beans ??
                FakeBeanRepository([const Bean(id: 'a', name: 'Guji')], bags),
          ),
          brewRepositoryProvider.overrideWithValue(
            brews ?? FakeBrewRepository(shots),
          ),
          nowProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);
      container.listen(bagsProvider, (_, _) {});
      container.listen(brewsProvider, (_, _) {});
      container.listen(currentBagsProvider, (_, _) {});
      container.listen(allUsedUpBeanIdsProvider, (_, _) {});
      container.listen(bagRemovalDatesProvider, (_, _) {});
      await container.read(bagsProvider.future);
      await container.read(brewsProvider.future);
      return container;
    }

    final old = bag('old', DateTime(2026, 10, 3));
    final recent = bag('new', DateTime(2026, 11, 21), size: 250);
    final usedUpOn = DateTime(2026, 12, 1, 8);

    group('currentBagsProvider', () {
      test('has no entry for a bean whose bags are all used up', () async {
        final container = await ready(
          bags: [old],
          shots: [shot('1', 'old', 100, usedUpOn)],
        );

        expect(container.read(currentBagsProvider), isEmpty);
      });

      test('moves on to the next bag once the oldest is used up', () async {
        final container = await ready(
          bags: [old, recent],
          shots: [shot('1', 'old', 100, usedUpOn)],
        );

        expect(container.read(currentBagsProvider)['a']!.id, 'new');
      });
    });

    group('allUsedUpBeanIdsProvider', () {
      test('has a bean whose bags are all used up', () async {
        final container = await ready(
          bags: [old],
          shots: [shot('1', 'old', 100, usedUpOn)],
        );

        expect(container.read(allUsedUpBeanIdsProvider), {'a'});
      });

      test('does not have a bean with a bag still in use', () async {
        final container = await ready(
          bags: [old, recent],
          shots: [shot('1', 'old', 100, usedUpOn)],
        );

        expect(container.read(allUsedUpBeanIdsProvider), isEmpty);
      });

      test('does not have a bean with no bags at all', () async {
        final container = await ready(bags: []);

        expect(container.read(allUsedUpBeanIdsProvider), isEmpty);
      });

      test('a bean with an unsized bag is never all used up', () async {
        final container = await ready(
          bags: [bag('x', DateTime(2026, 10, 3), size: null)],
          shots: [shot('1', 'x', 500, usedUpOn)],
        );

        expect(container.read(allUsedUpBeanIdsProvider), isEmpty);
      });
    });

    group('bagRemovalDatesProvider', () {
      test('is 30 days after the last shot that used the bag up', () async {
        final container = await ready(
          bags: [old],
          shots: [shot('1', 'old', 100, usedUpOn)],
        );

        expect(container.read(bagRemovalDatesProvider), {
          'old': DateTime(2026, 12, 31),
        });
      });

      test('has no entry for a bag that still has beans left', () async {
        final container = await ready(
          bags: [old],
          shots: [shot('1', 'old', 40, usedUpOn)],
        );

        expect(container.read(bagRemovalDatesProvider), isEmpty);
      });

      test('goes away if the shot that used the bag up is deleted', () async {
        final brews = FakeBrewRepository([shot('1', 'old', 100, usedUpOn)]);
        final container = await ready(bags: [old], brews: brews);
        expect(container.read(bagRemovalDatesProvider), isNotEmpty);

        await brews.delete('1');
        await pumpEventQueue();
        await pumpEventQueue();

        expect(container.read(bagRemovalDatesProvider), isEmpty);
      });
    });

    group('bagCleanupProvider', () {
      test('removes a bag that has been used up for 30 days', () async {
        final beans = FakeBeanRepository(
          [const Bean(id: 'a', name: 'Guji')],
          [old, recent],
        );
        final container = await ready(
          bags: [],
          beans: beans,
          brews: FakeBrewRepository([
            shot('1', 'old', 100, DateTime(2026, 11, 10, 8)),
          ]),
        );

        final removed = await container.read(bagCleanupProvider.future);

        expect(removed, 1);
        expect(beans.bags.map((b) => b.id), ['new']);
        expect(beans.deletedBags.map((b) => b.id), [
          'old',
        ], reason: 'deleted, not purged');
      });

      test('leaves a bag used up less than 30 days ago', () async {
        final beans = FakeBeanRepository(
          [const Bean(id: 'a', name: 'Guji')],
          [old],
        );
        final container = await ready(
          bags: [],
          beans: beans,
          brews: FakeBrewRepository([
            shot('1', 'old', 100, DateTime(2026, 12, 1, 8)),
          ]),
        );

        expect(await container.read(bagCleanupProvider.future), 0);
        expect(beans.bags, hasLength(1));
      });

      test('leaves a bag that still has beans left, however old', () async {
        final beans = FakeBeanRepository(
          [const Bean(id: 'a', name: 'Guji')],
          [old],
        );
        final container = await ready(
          bags: [],
          beans: beans,
          brews: FakeBrewRepository([
            shot('1', 'old', 40, DateTime(2026, 1, 1)),
          ]),
        );

        expect(await container.read(bagCleanupProvider.future), 0);
        expect(beans.bags, hasLength(1));
      });

      test('leaves a bag of unknown size, however old', () async {
        final unsized = bag('x', DateTime(2026, 1, 1), size: null);
        final beans = FakeBeanRepository(
          [const Bean(id: 'a', name: 'Guji')],
          [unsized],
        );
        final container = await ready(bags: [], beans: beans);

        expect(await container.read(bagCleanupProvider.future), 0);
        expect(beans.bags, [unsized]);
      });

      test('runs only once however often it is read', () async {
        final beans = FakeBeanRepository(
          [const Bean(id: 'a', name: 'Guji')],
          [old],
        );
        final container = await ready(
          bags: [],
          beans: beans,
          brews: FakeBrewRepository([
            shot('1', 'old', 100, DateTime(2026, 11, 1, 8)),
          ]),
        );

        expect(await container.read(bagCleanupProvider.future), 1);
        expect(await container.read(bagCleanupProvider.future), 1);
        expect(beans.deletedBags, hasLength(1));
      });

      test('a failure is swallowed and reports nothing removed', () async {
        final container = ProviderContainer(
          retry: (_, _) => null,
          overrides: [
            beanRepositoryProvider.overrideWithValue(FailingBeanRepository()),
            brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
            nowProvider.overrideWithValue(() => now),
          ],
        );
        addTearDown(container.dispose);

        expect(await container.read(bagCleanupProvider.future), 0);
        expect(container.read(bagCleanupProvider).hasError, isFalse);
      });
    });
  });
}
