import 'package:brewshare/core/database/app_database.dart';
import 'package:brewshare/features/beans/data/drift_bean_repository.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

final _added = DateTime(2026, 12, 1, 12);

Bean _bean(String id, {String? name}) => Bean(id: id, name: name ?? id);

Bag _bag(String id, String beanId, {DateTime? roast, double? size}) =>
    Bag(id: id, beanId: beanId, addedAt: _added, roastDate: roast, sizeG: size);

void main() {
  late AppDatabase db;
  late DriftBeanRepository repo;
  late DateTime clock;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = DateTime(2026, 12, 1, 12);
    // Each call advances the fake clock by one minute.
    repo = DriftBeanRepository(
      db,
      now: () => clock = clock.add(const Duration(minutes: 1)),
    );
  });
  tearDown(() => db.close());

  Future<List<String>> beanIds() async =>
      (await db.select(db.beans).get()).map((r) => r.id).toList()..sort();
  Future<List<String>> bagIds() async =>
      (await db.select(db.bags).get()).map((r) => r.id).toList()..sort();
  Future<List<String>> liveBagIds() async =>
      (await repo.watchBags().first).map((b) => b.id).toList()..sort();

  group('add', () {
    test('saves the bean and its first bag together', () async {
      await repo.add(_bean('a', name: 'Guji'), _bag('g1', 'a'));

      expect(await repo.watchAll().first, [_bean('a', name: 'Guji')]);
      expect(await repo.watchBags().first, [_bag('g1', 'a')]);
    });

    test('round-trips every field of the bean and the bag', () async {
      const bean = Bean(
        id: 'a',
        name: 'Guji Natural',
        roaster: 'Onyx',
        origin: 'Ethiopia',
        roastLevel: RoastLevel.medium,
      );
      final bag = _bag('g1', 'a', roast: DateTime(2026, 11, 20), size: 250.5);

      await repo.add(bean, bag);

      expect(await repo.watchAll().first, [bean]);
      expect(await repo.watchBags().first, [bag]);
    });

    test('keeps every roast level intact', () async {
      for (final level in RoastLevel.values) {
        await repo.add(
          Bean(id: level.name, name: level.name, roastLevel: level),
          _bag('bag-${level.name}', level.name),
        );
      }

      final byId = {
        for (final b in await repo.watchAll().first) b.id: b.roastLevel,
      };
      expect(byId, {for (final l in RoastLevel.values) l.name: l});
    });

    test(
      'stores timestamps: the bean from the clock, the bag keeps its added time',
      () async {
        await repo.add(_bean('a'), _bag('g1', 'a'));

        final bean = await db.select(db.beans).getSingle();
        expect(bean.createdAt, DateTime(2026, 12, 1, 12, 1));
        expect(bean.deletedAt, isNull);
        final bag = await db.select(db.bags).getSingle();
        expect(bag.createdAt, _added);
        expect(bag.updatedAt, DateTime(2026, 12, 1, 12, 1));
        expect(bag.deletedAt, isNull);
      },
    );

    test('lists the most recently added bean first', () async {
      await repo.add(_bean('first'), _bag('g1', 'first'));
      await repo.add(_bean('second'), _bag('g2', 'second'));
      await repo.add(_bean('third'), _bag('g3', 'third'));

      final ids = (await repo.watchAll().first).map((b) => b.id);
      expect(ids, ['third', 'second', 'first']);
    });

    test('a duplicate bean id fails and leaves no extra bag behind', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));

      await expectLater(
        repo.add(_bean('a'), _bag('g2', 'a')),
        throwsA(anything),
      );

      expect(await beanIds(), ['a']);
      expect(await bagIds(), ['g1'], reason: 'the second bag was rolled back');
    });

    test('a duplicate bag id fails and leaves no extra bean behind', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));

      await expectLater(
        repo.add(_bean('b'), _bag('g1', 'b')),
        throwsA(anything),
      );

      expect(await beanIds(), ['a']);
    });

    test('is empty when nothing has been added', () async {
      expect(await repo.watchAll().first, isEmpty);
      expect(await repo.watchBags().first, isEmpty);
    });

    test('emits again when a bean is added', () async {
      final emissions = expectLater(
        repo.watchAll().map((l) => l.map((b) => b.id).toList()),
        emitsInOrder([
          <String>[],
          ['a'],
        ]),
      );

      await Future<void>.delayed(Duration.zero);
      await repo.add(_bean('a'), _bag('g1', 'a'));

      await emissions;
    });
  });

  group('update', () {
    const full = Bean(
      id: 'a',
      name: 'Guji Natural',
      roaster: 'Onyx',
      origin: 'Ethiopia',
      roastLevel: RoastLevel.light,
    );

    test('replaces every field', () async {
      await repo.add(full, _bag('g1', 'a'));
      const changed = Bean(
        id: 'a',
        name: 'Guji Washed',
        roaster: 'Tim Wendelboe',
        origin: 'Kenya',
        roastLevel: RoastLevel.dark,
      );

      await repo.update(changed);

      expect(await repo.watchAll().first, [changed]);
    });

    test('clears optional fields that are now null', () async {
      await repo.add(full, _bag('g1', 'a'));

      await repo.update(const Bean(id: 'a', name: 'Guji Natural'));

      final stored = (await repo.watchAll().first).single;
      expect(stored.roaster, isNull);
      expect(stored.origin, isNull);
      expect(stored.roastLevel, isNull);
    });

    test('keeps the creation time and bumps the update time', () async {
      await repo.add(full, _bag('g1', 'a'));

      await repo.update(const Bean(id: 'a', name: 'Renamed'));

      final row = await db.select(db.beans).getSingle();
      expect(row.createdAt, DateTime(2026, 12, 1, 12, 1));
      expect(row.updatedAt, DateTime(2026, 12, 1, 12, 2));
      expect(row.deletedAt, isNull);
    });

    test('does not change the bean\'s place in the list', () async {
      await repo.add(_bean('first'), _bag('g1', 'first'));
      await repo.add(_bean('second'), _bag('g2', 'second'));

      await repo.update(const Bean(id: 'first', name: 'Renamed'));

      expect((await repo.watchAll().first).map((b) => b.id), [
        'second',
        'first',
      ]);
    });

    test('leaves its bags and other beans alone', () async {
      await repo.add(full, _bag('g1', 'a', size: 250));
      await repo.add(_bean('b'), _bag('g2', 'b'));

      await repo.update(const Bean(id: 'a', name: 'Renamed'));

      expect(await repo.watchBags().first, hasLength(2));
      expect(
        (await repo.watchBags().first).firstWhere((g) => g.id == 'g1').sizeG,
        250,
      );
      expect(
        (await repo.watchAll().first).firstWhere((b) => b.id == 'b').name,
        'b',
      );
    });

    test('throws for an unknown id', () async {
      await expectLater(repo.update(_bean('missing')), throwsStateError);
    });

    test('throws for a deleted bean and does not bring it back', () async {
      await repo.add(full, _bag('g1', 'a'));
      await repo.delete('a');

      await expectLater(
        repo.update(const Bean(id: 'a', name: 'Renamed')),
        throwsStateError,
      );
      expect(await repo.watchAll().first, isEmpty);
    });
  });

  group('delete', () {
    test('hides the bean and all its bags', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.addBag(_bag('g2', 'a'));
      await repo.add(_bean('b'), _bag('g3', 'b'));

      await repo.delete('a');

      expect((await repo.watchAll().first).map((b) => b.id), ['b']);
      expect(await liveBagIds(), ['g3']);
    });

    test('keeps the rows, all marked deleted at the same moment', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.addBag(_bag('g2', 'a'));

      await repo.delete('a');

      final bean = await db.select(db.beans).getSingle();
      final bags = await db.select(db.bags).get();
      expect(bean.deletedAt, isNotNull);
      expect(bags, hasLength(2));
      expect(bags.map((b) => b.deletedAt), everyElement(bean.deletedAt));
    });

    test('leaves the bags of other beans alone', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.add(_bean('b'), _bag('g2', 'b'));

      await repo.delete('a');

      final other = (await db.select(db.bags).get()).firstWhere(
        (b) => b.id == 'g2',
      );
      expect(other.deletedAt, isNull);
    });

    test('does not change when an already-deleted bag was deleted', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.addBag(_bag('g2', 'a'));
      await repo.deleteBag('g1');
      final before = (await db.select(db.bags).get()).firstWhere(
        (b) => b.id == 'g1',
      );

      await repo.delete('a');

      final after = (await db.select(db.bags).get()).firstWhere(
        (b) => b.id == 'g1',
      );
      expect(after.deletedAt, before.deletedAt);
    });

    test('does nothing for an unknown id', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));

      await repo.delete('missing');

      expect(await repo.watchAll().first, hasLength(1));
      expect(await liveBagIds(), ['g1']);
    });

    test('deleting twice keeps the first deletion time', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));

      await repo.delete('a');
      final first = (await db.select(db.beans).getSingle()).deletedAt;
      await repo.delete('a');

      expect((await db.select(db.beans).getSingle()).deletedAt, first);
    });

    test('emits again when a bean is deleted', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));

      final emissions = expectLater(
        repo.watchAll().map((l) => l.map((b) => b.id).toList()),
        emitsInOrder([
          ['a'],
          <String>[],
        ]),
      );
      await Future<void>.delayed(Duration.zero);
      await repo.delete('a');

      await emissions;
    });
  });

  group('restore', () {
    test('brings back the bean and its bags', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.addBag(_bag('g2', 'a'));
      await repo.delete('a');

      await repo.restore('a');

      expect((await repo.watchAll().first).map((b) => b.id), ['a']);
      expect(await liveBagIds(), ['g1', 'g2']);
    });

    test(
      'brings back a bag deleted earlier only if it went with the bean',
      () async {
        await repo.add(_bean('a'), _bag('g1', 'a'));
        await repo.addBag(_bag('g2', 'a'));
        await repo.deleteBag('g1'); // deleted on its own, earlier
        await repo.delete('a');

        await repo.restore('a');

        expect(await liveBagIds(), ['g2'], reason: 'g1 stays deleted');
      },
    );

    test('keeps every field of the restored bean and bag', () async {
      const bean = Bean(
        id: 'a',
        name: 'Guji',
        roaster: 'Onyx',
        roastLevel: RoastLevel.medium,
      );
      final bag = _bag('g1', 'a', roast: DateTime(2026, 11, 20), size: 250);
      await repo.add(bean, bag);
      await repo.delete('a');

      await repo.restore('a');

      expect(await repo.watchAll().first, [bean]);
      expect(await repo.watchBags().first, [bag]);
    });

    test('clears the deletion time and bumps the update time', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.delete('a');

      await repo.restore('a');

      final bean = await db.select(db.beans).getSingle();
      final bag = await db.select(db.bags).getSingle();
      expect(bean.deletedAt, isNull);
      expect(bag.deletedAt, isNull);
      expect(bean.updatedAt, DateTime(2026, 12, 1, 12, 3));
    });

    test('does nothing for a bean that is not deleted', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));

      await repo.restore('a');

      expect(
        (await db.select(db.beans).getSingle()).updatedAt,
        DateTime(2026, 12, 1, 12, 1),
      );
    });

    test('does nothing for an unknown id', () async {
      await repo.restore('missing');
      expect(await repo.watchAll().first, isEmpty);
    });

    test('a purged bean cannot be restored', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.delete('a');
      await repo.purgeDeletedBefore(DateTime(2100));

      await repo.restore('a');

      expect(await repo.watchAll().first, isEmpty);
      expect(await liveBagIds(), isEmpty);
    });

    test('a restored bean can be deleted again, with its bags', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.delete('a');
      await repo.restore('a');

      await repo.delete('a');

      expect(await repo.watchAll().first, isEmpty);
      expect(await liveBagIds(), isEmpty);
    });
  });

  group('bags', () {
    setUp(() => repo.add(_bean('a'), _bag('g1', 'a', size: 250)));

    test('addBag adds another bag to the bean', () async {
      await repo.addBag(
        _bag('g2', 'a', roast: DateTime(2026, 11, 28), size: 340),
      );

      expect(await liveBagIds(), ['g1', 'g2']);
      final g2 = (await repo.watchBags().first).firstWhere((g) => g.id == 'g2');
      expect(g2.sizeG, 340);
      expect(g2.roastDate, DateTime(2026, 11, 28));
    });

    test('addBag throws for a duplicate id', () async {
      await expectLater(repo.addBag(_bag('g1', 'a')), throwsA(anything));
      expect(await liveBagIds(), ['g1']);
    });

    test('watchBags emits when a bag is added', () async {
      final emissions = expectLater(
        repo.watchBags().map((l) => l.length),
        emitsInOrder([1, 2]),
      );
      await Future<void>.delayed(Duration.zero);
      await repo.addBag(_bag('g2', 'a'));

      await emissions;
    });

    group('updateBag', () {
      test('replaces every field', () async {
        await repo.updateBag(
          _bag('g1', 'a', roast: DateTime(2026, 11, 28), size: 340),
        );

        final bag = (await repo.watchBags().first).single;
        expect(bag.roastDate, DateTime(2026, 11, 28));
        expect(bag.sizeG, 340);
      });

      test('clears the roast date and size when they are now null', () async {
        await repo.updateBag(
          _bag('g1', 'a', roast: DateTime(2026, 11, 28), size: 340),
        );

        await repo.updateBag(_bag('g1', 'a'));

        final bag = (await repo.watchBags().first).single;
        expect(bag.roastDate, isNull);
        expect(bag.sizeG, isNull);
      });

      test('keeps the added time and bumps the update time', () async {
        await repo.updateBag(_bag('g1', 'a', size: 300));

        final row = await db.select(db.bags).getSingle();
        expect(row.createdAt, _added);
        expect(row.updatedAt, DateTime(2026, 12, 1, 12, 2));
      });

      test('throws for an unknown bag', () async {
        await expectLater(
          repo.updateBag(_bag('missing', 'a')),
          throwsStateError,
        );
      });

      test('throws for a deleted bag and does not bring it back', () async {
        await repo.deleteBag('g1');

        await expectLater(
          repo.updateBag(_bag('g1', 'a', size: 300)),
          throwsStateError,
        );
        expect(await liveBagIds(), isEmpty);
      });
    });

    group('deleteBag', () {
      test('hides only that bag', () async {
        await repo.addBag(_bag('g2', 'a'));

        await repo.deleteBag('g1');

        expect(await liveBagIds(), ['g2']);
        expect((await repo.watchAll().first).map((b) => b.id), ['a']);
      });

      test('keeps the row and records when it was deleted', () async {
        await repo.deleteBag('g1');

        final row = await db.select(db.bags).getSingle();
        expect(row.deletedAt, DateTime(2026, 12, 1, 12, 2));
      });

      test('does nothing for an unknown bag', () async {
        await repo.deleteBag('missing');

        expect(await liveBagIds(), ['g1']);
      });

      test('deleting twice keeps the first deletion time', () async {
        await repo.deleteBag('g1');
        final first = (await db.select(db.bags).getSingle()).deletedAt;
        expect(first, isNotNull);

        await repo.deleteBag('g1');

        expect((await db.select(db.bags).getSingle()).deletedAt, first);
      });
    });

    group('restoreBag', () {
      test('brings the bag back unchanged', () async {
        final before = (await repo.watchBags().first).single;
        await repo.deleteBag('g1');

        await repo.restoreBag('g1');

        expect(await repo.watchBags().first, [before]);
        expect((await db.select(db.bags).getSingle()).deletedAt, isNull);
      });

      test('does nothing for a live or unknown bag', () async {
        await repo.restoreBag('g1');
        await repo.restoreBag('missing');

        expect(await liveBagIds(), ['g1']);
        expect(
          (await db.select(db.bags).getSingle()).updatedAt,
          DateTime(2026, 12, 1, 12, 1),
        );
      });

      test('a purged bag cannot be restored', () async {
        await repo.deleteBag('g1');
        await repo.purgeDeletedBefore(DateTime(2100));

        await repo.restoreBag('g1');

        expect(await liveBagIds(), isEmpty);
      });
    });
  });

  group('purgeDeletedBefore', () {
    DriftBeanRepository repoAt(DateTime Function() now) =>
        DriftBeanRepository(db, now: now);

    test('removes a bean and its bags deleted before the cutoff', () async {
      var t = DateTime(2026, 10, 1);
      final r = repoAt(() => t);
      await r.add(_bean('old'), _bag('g1', 'old'));
      await r.addBag(_bag('g2', 'old'));
      t = DateTime(2026, 10, 2);
      await r.delete('old');

      final removed = await r.purgeDeletedBefore(DateTime(2026, 11, 1));

      expect(removed, 3, reason: 'one bean and two bags');
      expect(await beanIds(), isEmpty);
      expect(await bagIds(), isEmpty);
    });

    test('keeps what was deleted at or after the cutoff', () async {
      var t = DateTime(2026, 10, 1);
      final r = repoAt(() => t);
      await r.add(_bean('exact'), _bag('g1', 'exact'));
      await r.add(_bean('recent'), _bag('g2', 'recent'));
      t = DateTime(2026, 11, 1);
      await r.delete('exact');
      t = DateTime(2026, 11, 5);
      await r.delete('recent');

      final removed = await r.purgeDeletedBefore(DateTime(2026, 11, 1));

      expect(removed, 0, reason: 'cutoff is exclusive');
      expect(await beanIds(), ['exact', 'recent']);
      expect(await bagIds(), ['g1', 'g2']);
    });

    test('never touches live beans and bags, however old', () async {
      await repo.add(_bean('live'), _bag('g1', 'live'));

      final removed = await repo.purgeDeletedBefore(DateTime(2100));

      expect(removed, 0);
      expect(await beanIds(), ['live']);
      expect(await liveBagIds(), ['g1']);
    });

    test(
      'removes a bag that was deleted on its own while its bean lives on',
      () async {
        var t = DateTime(2026, 10, 1);
        final r = repoAt(() => t);
        await r.add(_bean('a'), _bag('g1', 'a'));
        await r.addBag(_bag('g2', 'a'));
        t = DateTime(2026, 10, 5);
        await r.deleteBag('g1');

        final removed = await r.purgeDeletedBefore(DateTime(2026, 11, 1));

        expect(removed, 1);
        expect(await beanIds(), ['a']);
        expect(await bagIds(), ['g2']);
      },
    );

    test('removes only the expired ones when there is a mix', () async {
      var t = DateTime(2026, 10, 1);
      final r = repoAt(() => t);
      for (final id in ['live', 'expired', 'recent']) {
        await r.add(_bean(id), _bag('bag-$id', id));
      }
      t = DateTime(2026, 10, 10);
      await r.delete('expired');
      t = DateTime(2026, 11, 20);
      await r.delete('recent');

      final removed = await r.purgeDeletedBefore(DateTime(2026, 11, 1));

      expect(removed, 2);
      expect(await beanIds(), ['live', 'recent']);
      expect(await bagIds(), ['bag-live', 'bag-recent']);
    });

    test('returns 0 when there is nothing to purge', () async {
      expect(await repo.purgeDeletedBefore(DateTime(2100)), 0);
    });

    test('a purged id can be used again', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.delete('a');
      await repo.purgeDeletedBefore(DateTime(2100));

      await repo.add(_bean('a'), _bag('g1', 'a'));

      expect((await repo.watchAll().first).single.id, 'a');
    });
  });

  group('getBags', () {
    test('is empty when there are no bags', () async {
      expect(await repo.getBags(), isEmpty);
    });

    test('returns every live bag of every bean', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.addBag(_bag('g2', 'a', size: 340));
      await repo.add(_bean('b'), _bag('g3', 'b'));

      final bags = await repo.getBags();

      expect(bags.map((b) => b.id), unorderedEquals(['g1', 'g2', 'g3']));
    });

    test('returns every field of a bag', () async {
      final bag = _bag('g1', 'a', roast: DateTime(2026, 11, 20), size: 250.5);
      await repo.add(_bean('a'), bag);

      expect(await repo.getBags(), [bag]);
    });

    test('leaves out a bag deleted on its own', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.addBag(_bag('g2', 'a'));
      await repo.deleteBag('g1');

      expect((await repo.getBags()).map((b) => b.id), ['g2']);
    });

    test('leaves out the bags of a deleted bean', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.add(_bean('b'), _bag('g2', 'b'));
      await repo.delete('a');

      expect((await repo.getBags()).map((b) => b.id), ['g2']);
    });

    test('agrees with the live list', () async {
      await repo.add(_bean('a'), _bag('g1', 'a'));
      await repo.addBag(_bag('g2', 'a'));

      expect(
        await repo.getBags(),
        unorderedEquals(await repo.watchBags().first),
      );
    });
  });
}
