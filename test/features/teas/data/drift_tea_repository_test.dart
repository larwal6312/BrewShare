import 'package:brewshare/core/database/app_database.dart';
import 'package:brewshare/features/teas/data/drift_tea_repository.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _full = Tea(
  id: 'dhp',
  name: 'Da Hong Pao',
  type: TeaType.oolong,
  vendor: 'Yunnan Sourcing',
  origin: 'Wuyi, China',
  harvestYear: 2025,
);

void main() {
  late AppDatabase db;
  late DriftTeaRepository repo;
  late DateTime clock;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = DateTime(2026, 12, 1, 12);
    // Each call advances the fake clock by one minute.
    repo = DriftTeaRepository(
      db,
      now: () => clock = clock.add(const Duration(minutes: 1)),
    );
  });
  tearDown(() => db.close());

  Future<TeaRow> row(String id) =>
      (db.select(db.teas)..where((t) => t.id.equals(id))).getSingle();
  Future<List<String>> names() async =>
      (await repo.watchAll().first).map((t) => t.name).toList();

  group('add', () {
    test('round-trips every field', () async {
      await repo.add(_full);

      expect(await repo.watchAll().first, [_full]);
    });

    test('a tea with only a name', () async {
      const bare = Tea(id: 's', name: 'Sencha');
      await repo.add(bare);

      expect(await repo.watchAll().first, [bare]);
    });

    test('keeps every tea type intact', () async {
      for (final type in TeaType.values) {
        await repo.add(Tea(id: type.name, name: type.label, type: type));
      }

      final byId = {for (final t in await repo.watchAll().first) t.id: t};
      for (final type in TeaType.values) {
        expect(byId[type.name]!.type, type);
      }
    });

    test('stamps the creation and update time from the clock', () async {
      await repo.add(_full);

      final r = await row('dhp');
      expect(r.createdAt, DateTime(2026, 12, 1, 12, 1));
      expect(r.updatedAt, DateTime(2026, 12, 1, 12, 1));
      expect(r.deletedAt, isNull);
    });

    test('a duplicate id fails and keeps the first tea', () async {
      await repo.add(_full);

      await expectLater(
        repo.add(const Tea(id: 'dhp', name: 'Other')),
        throwsA(anything),
      );
      expect(await repo.watchAll().first, [_full]);
    });
  });

  group('watchAll', () {
    test('is empty when nothing has been added', () async {
      expect(await repo.watchAll().first, isEmpty);
    });

    test('lists teas by name, ignoring case', () async {
      await repo.add(const Tea(id: '1', name: 'sencha'));
      await repo.add(const Tea(id: '2', name: 'Assam'));
      await repo.add(const Tea(id: '3', name: 'Da Hong Pao'));

      expect(await names(), ['Assam', 'Da Hong Pao', 'sencha']);
    });

    test(
      'two teas with the same name: the one added first comes first',
      () async {
        await repo.add(const Tea(id: 'new', name: 'Sencha', vendor: 'B'));
        await repo.add(const Tea(id: 'old', name: 'Sencha', vendor: 'A'));

        expect((await repo.watchAll().first).map((t) => t.id), ['new', 'old']);
      },
    );

    test('emits again when a tea is added', () async {
      final emitted = <List<String>>[];
      final sub = repo.watchAll().listen(
        (teas) => emitted.add([for (final t in teas) t.id]),
      );
      addTearDown(sub.cancel);
      await pumpEventQueue();

      await repo.add(_full);
      await pumpEventQueue();

      expect(emitted, [
        <String>[],
        ['dhp'],
      ]);
    });
  });

  group('update', () {
    setUp(() => repo.add(_full));

    test('replaces every field', () async {
      const changed = Tea(
        id: 'dhp',
        name: 'Rou Gui',
        type: TeaType.black,
        vendor: 'Mei Leaf',
        origin: 'Fujian',
        harvestYear: 2024,
      );

      await repo.update(changed);

      expect(await repo.watchAll().first, [changed]);
    });

    test('clears optional fields that are now null', () async {
      await repo.update(const Tea(id: 'dhp', name: 'Da Hong Pao'));

      expect(await repo.watchAll().first, [
        const Tea(id: 'dhp', name: 'Da Hong Pao'),
      ]);
    });

    test('keeps the creation time and bumps the update time', () async {
      await repo.update(_full.copyWith(vendor: 'Mei Leaf'));

      final r = await row('dhp');
      expect(r.createdAt, DateTime(2026, 12, 1, 12, 1));
      expect(r.updatedAt, DateTime(2026, 12, 1, 12, 2));
    });

    test('a new name moves it in the list', () async {
      await repo.add(const Tea(id: 'a', name: 'Assam'));
      expect(await names(), ['Assam', 'Da Hong Pao']);

      await repo.update(_full.copyWith(name: 'Ali Shan'));

      expect(await names(), ['Ali Shan', 'Assam']);
    });

    test('leaves other teas alone', () async {
      const other = Tea(id: 's', name: 'Sencha', type: TeaType.green);
      await repo.add(other);

      await repo.update(_full.copyWith(name: 'Changed'));

      expect(await repo.watchAll().first, [
        _full.copyWith(name: 'Changed'),
        other,
      ]);
    });

    test('throws for an unknown id', () async {
      await expectLater(
        repo.update(const Tea(id: 'nope', name: 'X')),
        throwsStateError,
      );
    });

    test('throws for a deleted tea and does not bring it back', () async {
      await repo.delete('dhp');

      await expectLater(repo.update(_full), throwsStateError);
      expect(await repo.watchAll().first, isEmpty);
    });
  });

  group('delete', () {
    setUp(() => repo.add(_full));

    test('hides the tea from the list', () async {
      await repo.delete('dhp');

      expect(await repo.watchAll().first, isEmpty);
    });

    test('keeps the row and records when it was deleted', () async {
      await repo.delete('dhp');

      final r = await row('dhp');
      expect(r.deletedAt, DateTime(2026, 12, 1, 12, 2));
      expect(r.updatedAt, DateTime(2026, 12, 1, 12, 2));
    });

    test('leaves other teas alone', () async {
      await repo.add(const Tea(id: 's', name: 'Sencha'));

      await repo.delete('dhp');

      expect(await names(), ['Sencha']);
    });

    test('does nothing for an unknown id', () async {
      await repo.delete('nope');

      expect(await repo.watchAll().first, [_full]);
    });

    test('deleting twice keeps the first deletion time', () async {
      await repo.delete('dhp');
      await repo.delete('dhp');

      expect((await row('dhp')).deletedAt, DateTime(2026, 12, 1, 12, 2));
    });
  });

  group('restore', () {
    setUp(() => repo.add(_full));

    test('brings the tea back with every field', () async {
      await repo.delete('dhp');

      await repo.restore('dhp');

      expect(await repo.watchAll().first, [_full]);
    });

    test('clears the deletion time and bumps the update time', () async {
      await repo.delete('dhp');
      await repo.restore('dhp');

      final r = await row('dhp');
      expect(r.deletedAt, isNull);
      expect(r.updatedAt, DateTime(2026, 12, 1, 12, 3));
    });

    test('does nothing for a tea that is not deleted', () async {
      await repo.restore('dhp');

      expect((await row('dhp')).updatedAt, DateTime(2026, 12, 1, 12, 1));
    });

    test('does nothing for an unknown id', () async {
      await repo.restore('nope');

      expect(await repo.watchAll().first, [_full]);
    });

    test('a purged tea cannot be restored', () async {
      await repo.delete('dhp');
      await repo.purgeDeletedBefore(DateTime(2027));

      await repo.restore('dhp');

      expect(await repo.watchAll().first, isEmpty);
    });
  });

  group('purgeDeletedBefore', () {
    test('removes teas deleted before the cutoff, for good', () async {
      await repo.add(_full); // 12:01
      await repo.delete('dhp'); // 12:02

      final removed = await repo.purgeDeletedBefore(
        DateTime(2026, 12, 1, 12, 3),
      );

      expect(removed, 1);
      expect(await db.select(db.teas).get(), isEmpty);
    });

    test('keeps teas deleted at or after the cutoff', () async {
      await repo.add(_full); // 12:01
      await repo.delete('dhp'); // 12:02

      expect(await repo.purgeDeletedBefore(DateTime(2026, 12, 1, 12, 2)), 0);
      expect(await db.select(db.teas).get(), hasLength(1));
    });

    test('never removes live teas', () async {
      await repo.add(_full);

      expect(await repo.purgeDeletedBefore(DateTime(2030)), 0);
      expect(await repo.watchAll().first, [_full]);
    });
  });
}
