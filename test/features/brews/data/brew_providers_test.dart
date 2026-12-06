import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/database/app_database.dart';
import 'package:brewshare/core/database/database_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/data/drift_brew_repository.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_brew_repository.dart';

Brew _brew(String id) => Brew(
  id: id,
  brewedAt: DateTime(2026, 12, 1, 8),
  doseG: 18,
  details: EspressoDetails(yieldG: 36),
);

void main() {
  test(
    'brewRepositoryProvider uses the drift repository on the app database',
    () {
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      expect(
        container.read(brewRepositoryProvider),
        isA<DriftBrewRepository>(),
      );
    },
  );

  test('brewsProvider exposes the repository list', () async {
    final container = ProviderContainer(
      overrides: [
        brewRepositoryProvider.overrideWithValue(
          FakeBrewRepository([_brew('a')]),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(brewsProvider, (_, _) {});

    final list = await container.read(brewsProvider.future);
    expect(list.map((b) => b.id), ['a']);
  });

  test('brewsProvider follows changes in the repository', () async {
    final repo = FakeBrewRepository();
    final container = ProviderContainer(
      overrides: [brewRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    container.listen(brewsProvider, (_, _) {});

    expect(await container.read(brewsProvider.future), isEmpty);

    await repo.add(_brew('x'));
    await pumpEventQueue();

    expect(container.read(brewsProvider).value?.map((b) => b.id), ['x']);
  });

  group('lastDripMachineProvider', () {
    Brew drip(String id, DateTime at, String machine) => Brew(
      id: id,
      brewedAt: at,
      doseG: 30,
      details: DripDetails(waterG: 500, machine: machine),
    );

    test('is null while the brews are loading', () {
      final container = ProviderContainer(
        overrides: [
          brewRepositoryProvider.overrideWithValue(
            FakeBrewRepository([
              drip('d', DateTime(2026, 12, 1), 'Moccamaster'),
            ]),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(lastDripMachineProvider), isNull);
    });

    test('follows a newly saved drip brew', () async {
      final repo = FakeBrewRepository([
        drip('d', DateTime(2026, 12, 1), 'Moccamaster'),
      ]);
      final container = ProviderContainer(
        overrides: [brewRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      container.listen(lastDripMachineProvider, (_, _) {});
      await container.read(brewsProvider.future);
      expect(container.read(lastDripMachineProvider), 'Moccamaster');

      await repo.add(drip('e', DateTime(2026, 12, 2), 'Bonavita'));
      await pumpEventQueue();

      expect(container.read(lastDripMachineProvider), 'Bonavita');
    });
  });

  group('lastUsedMethodProvider', () {
    test('is espresso while the brews are loading', () {
      final container = ProviderContainer(
        overrides: [
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(lastUsedMethodProvider), BrewMethod.espresso);
    });

    test('is the method of the newest brew once loaded', () async {
      final container = ProviderContainer(
        overrides: [
          brewRepositoryProvider.overrideWithValue(
            FakeBrewRepository([
              _brew('shot'),
              Brew(
                id: 'pour',
                brewedAt: DateTime(2026, 12, 1, 9),
                doseG: 15,
                details: const PourOverDetails(waterG: 250),
              ),
            ]),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(lastUsedMethodProvider, (_, _) {});
      await container.read(brewsProvider.future);

      expect(container.read(lastUsedMethodProvider), BrewMethod.pourOver);
    });

    test('follows a newly saved brew', () async {
      final repo = FakeBrewRepository([
        Brew(
          id: 'pour',
          brewedAt: DateTime(2026, 12, 1, 7),
          doseG: 15,
          details: const PourOverDetails(waterG: 250),
        ),
      ]);
      final container = ProviderContainer(
        overrides: [brewRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      container.listen(lastUsedMethodProvider, (_, _) {});
      await container.read(brewsProvider.future);
      expect(container.read(lastUsedMethodProvider), BrewMethod.pourOver);

      await repo.add(_brew('shot'));
      await pumpEventQueue();

      expect(container.read(lastUsedMethodProvider), BrewMethod.espresso);
    });
  });

  group('brewProvider', () {
    test('emits the brew with that id', () async {
      final container = ProviderContainer(
        overrides: [
          brewRepositoryProvider.overrideWithValue(
            FakeBrewRepository([_brew('a'), _brew('b')]),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(brewProvider('b'), (_, _) {});

      final brew = await container.read(brewProvider('b').future);

      expect(brew?.id, 'b');
    });

    test('emits null for an unknown id', () async {
      final container = ProviderContainer(
        overrides: [
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
        ],
      );
      addTearDown(container.dispose);
      container.listen(brewProvider('nope'), (_, _) {});

      expect(await container.read(brewProvider('nope').future), isNull);
    });

    test('follows updates and deletion', () async {
      final repo = FakeBrewRepository([_brew('a')]);
      final container = ProviderContainer(
        overrides: [brewRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      container.listen(brewProvider('a'), (_, _) {});
      await container.read(brewProvider('a').future);

      await repo.update(_brew('a').copyWith(doseG: 20));
      await pumpEventQueue();
      expect(container.read(brewProvider('a')).value?.doseG, 20);

      await repo.delete('a');
      await pumpEventQueue();
      expect(container.read(brewProvider('a')).value, isNull);
    });
  });

  group('brewCleanupProvider', () {
    final now = DateTime(2026, 12, 31, 12);

    ProviderContainer containerFor(SpyBrewRepository repo) {
      final container = ProviderContainer(
        overrides: [
          brewRepositoryProvider.overrideWithValue(repo),
          nowProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('purges brews deleted more than 30 days before now', () async {
      final repo = SpyBrewRepository(purgeResult: 3);
      final container = containerFor(repo);

      final removed = await container.read(brewCleanupProvider.future);

      expect(removed, 3);
      expect(repo.purgeCutoffs, [now.subtract(const Duration(days: 30))]);
    });

    test('runs only once however often it is read', () async {
      final repo = SpyBrewRepository();
      final container = containerFor(repo);

      await container.read(brewCleanupProvider.future);
      await container.read(brewCleanupProvider.future);
      container.read(brewCleanupProvider);

      expect(repo.purgeCutoffs, hasLength(1));
    });

    test(
      'a failing clean-up is swallowed and reports nothing removed',
      () async {
        final repo = SpyBrewRepository(failOnPurge: true);
        final container = containerFor(repo);

        final removed = await container.read(brewCleanupProvider.future);

        expect(removed, 0);
        expect(container.read(brewCleanupProvider).hasError, isFalse);
      },
    );
  });
}
