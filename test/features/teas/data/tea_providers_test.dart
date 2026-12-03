import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/database/app_database.dart';
import 'package:brewshare/core/database/database_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/teas/data/drift_tea_repository.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_tea_repository.dart';

Brew _tea(String id, DateTime at, {String? teaId}) => Brew(
  id: id,
  brewedAt: at,
  doseG: 2.5,
  details: const TeaDetails(waterG: 250),
  teaId: teaId,
);

ProviderContainer _container({
  List<Tea> teas = const [],
  List<Brew> brews = const [],
}) {
  final container = ProviderContainer(
    overrides: [
      teaRepositoryProvider.overrideWithValue(FakeTeaRepository(teas)),
      brewRepositoryProvider.overrideWithValue(FakeBrewRepository(brews)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test(
    'teaRepositoryProvider uses the drift repository on the app database',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final repo = container.read(teaRepositoryProvider);
      expect(repo, isA<DriftTeaRepository>());

      await repo.add(const Tea(id: 't', name: 'Sencha'));
      expect(await db.select(db.teas).get(), hasLength(1));
    },
  );

  group('teasProvider', () {
    test('lists the teas by name', () async {
      final container = _container(
        teas: const [
          Tea(id: '1', name: 'Sencha'),
          Tea(id: '2', name: 'Assam'),
        ],
      );
      container.listen(teasProvider, (_, _) {});

      final teas = await container.read(teasProvider.future);

      expect(teas.map((t) => t.name), ['Assam', 'Sencha']);
    });

    test('follows changes', () async {
      final repo = FakeTeaRepository();
      final container = ProviderContainer(
        overrides: [teaRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      container.listen(teasProvider, (_, _) {});
      await container.read(teasProvider.future);

      await repo.add(const Tea(id: 't', name: 'Sencha'));
      await pumpEventQueue();

      expect(container.read(teasProvider).value!.single.name, 'Sencha');
    });
  });

  group('teaNamesProvider', () {
    test('maps each tea id to its name', () async {
      final container = _container(
        teas: const [
          Tea(id: '1', name: 'Sencha'),
          Tea(id: '2', name: 'Assam'),
        ],
      );
      container.listen(teaNamesProvider, (_, _) {});
      await container.read(teasProvider.future);

      expect(container.read(teaNamesProvider), {'1': 'Sencha', '2': 'Assam'});
    });

    test('is empty while the teas are loading', () {
      final container = ProviderContainer(
        overrides: [
          teaRepositoryProvider.overrideWithValue(NeverLoadingTeaRepository()),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(teaNamesProvider), isEmpty);
    });

    test('is empty when the teas fail to load', () async {
      final container = ProviderContainer(
        overrides: [
          teaRepositoryProvider.overrideWithValue(FailingTeaRepository()),
        ],
      );
      addTearDown(container.dispose);
      container.listen(teaNamesProvider, (_, _) {});
      await pumpEventQueue();

      expect(container.read(teaNamesProvider), isEmpty);
    });
  });

  group('lastUsedTeaIdProvider', () {
    test('is the tea of the latest brew with a tea', () async {
      final container = _container(
        teas: const [
          Tea(id: 'dhp', name: 'Da Hong Pao'),
          Tea(id: 'sencha', name: 'Sencha'),
        ],
        brews: [
          _tea('a', DateTime(2026, 12, 1, 8), teaId: 'dhp'),
          _tea('b', DateTime(2026, 12, 2, 8), teaId: 'sencha'),
          _tea('c', DateTime(2026, 12, 3, 8)),
        ],
      );
      container.listen(lastUsedTeaIdProvider, (_, _) {});
      await container.read(brewsProvider.future);
      await container.read(teasProvider.future);

      expect(container.read(lastUsedTeaIdProvider), 'sencha');
    });

    test('is null while loading', () {
      final container = _container(
        teas: const [Tea(id: 'dhp', name: 'Da Hong Pao')],
        brews: [_tea('a', DateTime(2026, 12, 1), teaId: 'dhp')],
      );

      expect(container.read(lastUsedTeaIdProvider), isNull);
    });
  });

  group('teaBrewsProvider', () {
    test('only the brews made with that tea, newest first', () async {
      final container = _container(
        brews: [
          _tea('old', DateTime(2026, 12, 1, 8), teaId: 'dhp'),
          _tea('other', DateTime(2026, 12, 1, 9), teaId: 'sencha'),
          _tea('no-tea', DateTime(2026, 12, 1, 10)),
          _tea('new', DateTime(2026, 12, 1, 11), teaId: 'dhp'),
        ],
      );
      container.listen(teaBrewsProvider('dhp'), (_, _) {});
      await container.read(brewsProvider.future);

      expect(container.read(teaBrewsProvider('dhp')).map((b) => b.id), [
        'new',
        'old',
      ]);
    });

    test('is empty for a tea with no brews', () async {
      final container = _container(
        brews: [_tea('a', DateTime(2026, 12, 1), teaId: 'dhp')],
      );
      container.listen(teaBrewsProvider('sencha'), (_, _) {});
      await container.read(brewsProvider.future);

      expect(container.read(teaBrewsProvider('sencha')), isEmpty);
    });

    test('is empty while the brews are loading', () {
      final container = _container(
        brews: [_tea('a', DateTime(2026, 12, 1), teaId: 'dhp')],
      );

      expect(container.read(teaBrewsProvider('dhp')), isEmpty);
    });
  });

  group('teaCleanupProvider', () {
    final now = DateTime(2026, 12, 31, 12);

    ProviderContainer containerFor(SpyTeaRepository repo) {
      final container = ProviderContainer(
        overrides: [
          teaRepositoryProvider.overrideWithValue(repo),
          nowProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('purges teas deleted more than 30 days before now', () async {
      final repo = SpyTeaRepository(purgeResult: 2);
      final container = containerFor(repo);

      final removed = await container.read(teaCleanupProvider.future);

      expect(removed, 2);
      expect(repo.purgeCutoffs, [now.subtract(const Duration(days: 30))]);
    });

    test('runs only once however often it is read', () async {
      final repo = SpyTeaRepository();
      final container = containerFor(repo);

      await container.read(teaCleanupProvider.future);
      await container.read(teaCleanupProvider.future);
      container.read(teaCleanupProvider);

      expect(repo.purgeCutoffs, hasLength(1));
    });

    test(
      'a failing clean-up is swallowed and reports nothing removed',
      () async {
        final container = containerFor(SpyTeaRepository(failOnPurge: true));

        expect(await container.read(teaCleanupProvider.future), 0);
        expect(container.read(teaCleanupProvider).hasError, isFalse);
      },
    );
  });
}
