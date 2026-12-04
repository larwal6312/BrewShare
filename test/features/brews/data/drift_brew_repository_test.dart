import 'package:brewshare/core/database/app_database.dart';
import 'package:brewshare/features/brews/data/drift_brew_repository.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Brew _brew(String id, DateTime at, {double dose = 18, double out = 36}) => Brew(
  id: id,
  brewedAt: at,
  doseG: dose,
  details: EspressoDetails(yieldG: out),
);

void main() {
  late AppDatabase db;
  late DriftBrewRepository repo;
  late DateTime clock;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = DateTime(2026, 12, 1, 12);
    // Each call advances the fake clock by one minute.
    repo = DriftBrewRepository(
      db,
      now: () => clock = clock.add(const Duration(minutes: 1)),
    );
  });
  tearDown(() => db.close());

  group('watchAll', () {
    test('is empty when nothing has been added', () async {
      expect(await repo.watchAll().first, isEmpty);
    });

    test('returns an added brew with only the required fields', () async {
      final brew = _brew('a', DateTime(2026, 12, 1, 8));
      await repo.add(brew);

      expect(await repo.watchAll().first, [brew]);
    });

    test('round-trips every field', () async {
      final brew = Brew(
        id: 'full',
        brewedAt: DateTime(2026, 12, 1, 8, 30),
        doseG: 18.5,
        details: EspressoDetails(
          yieldG: 37.2,
          shotTimeS: 28,
          pressureBar: 9,
          preinfusionS: 6,
        ),
        grindSetting: '14',
        waterTempC: 93.5,
        rating: 8.5,
        taste: Taste.balanced,
        notes: 'Sweet, caramel',
        beanId: 'bean-1',
        bagShares: const [
          BagShare(bagId: 'bag-1', grams: 10),
          BagShare(bagId: 'bag-2', grams: 8.5),
        ],
        basedOnBrewId: 'earlier-shot',
        flavors: const [FlavorTag.citrus, FlavorTag.honey],
      );
      await repo.add(brew);

      expect(await repo.watchAll().first, [brew]);
    });

    test('keeps every taste value intact', () async {
      for (final taste in Taste.values) {
        await repo.add(
          Brew(
            id: taste.name,
            brewedAt: DateTime(2026, 12, 1, 8),
            doseG: 18,
            details: EspressoDetails(yieldG: 36),
            taste: taste,
          ),
        );
      }

      final byId = {for (final b in await repo.watchAll().first) b.id: b.taste};
      expect(byId, {for (final t in Taste.values) t.name: t});
    });

    test('lists newest brew first', () async {
      await repo.add(_brew('old', DateTime(2026, 11, 29, 8)));
      await repo.add(_brew('new', DateTime(2026, 12, 1, 8)));
      await repo.add(_brew('mid', DateTime(2026, 11, 30, 8)));

      final ids = (await repo.watchAll().first).map((b) => b.id);
      expect(ids, ['new', 'mid', 'old']);
    });

    test('breaks ties by most recently created', () async {
      final at = DateTime(2026, 12, 1, 8);
      await repo.add(_brew('first', at));
      await repo.add(_brew('second', at));

      final ids = (await repo.watchAll().first).map((b) => b.id);
      expect(ids, ['second', 'first']);
    });

    test('emits again when a brew is added', () async {
      final emissions = expectLater(
        repo.watchAll().map((l) => l.map((b) => b.id).toList()),
        emitsInOrder([
          <String>[],
          ['a'],
        ]),
      );

      await Future<void>.delayed(Duration.zero);
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));

      await emissions;
    });

    test('emits again when a brew is deleted', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));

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

  group('add', () {
    test('stores created and updated timestamps from the clock', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));

      final row = await db.select(db.brews).getSingle();
      expect(row.createdAt, DateTime(2026, 12, 1, 12, 1));
      expect(row.updatedAt, DateTime(2026, 12, 1, 12, 1));
      expect(row.deletedAt, isNull);
    });

    test('throws when the id already exists', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));

      await expectLater(
        repo.add(_brew('a', DateTime(2026, 12, 1, 9))),
        throwsA(anything),
      );
      expect(await repo.watchAll().first, hasLength(1));
    });

    test('reads back as espresso with its details', () async {
      final brew = Brew(
        id: 'a',
        brewedAt: DateTime(2026, 12, 1, 8),
        doseG: 18,
        details: const EspressoDetails(
          yieldG: 36,
          shotTimeS: 28,
          pressureBar: 9,
          preinfusionS: 6,
        ),
      );
      await repo.add(brew);

      final read = (await repo.watchAll().first).single;
      expect(read.espresso, brew.details);
    });
  });

  group('pour-over', () {
    Brew pourOver(String id, {PourOverDetails? details}) => Brew(
      id: id,
      brewedAt: DateTime(2026, 12, 1, 8),
      doseG: 15,
      details: details ?? const PourOverDetails(waterG: 250),
      grindSetting: '24',
      waterTempC: 94,
    );

    test('is stored and read back with all its details', () async {
      final brew = pourOver(
        'p',
        details: const PourOverDetails(
          waterG: 250,
          bloomWaterG: 45,
          bloomS: 40,
          pours: 3,
          totalTimeS: 190,
        ),
      );
      await repo.add(brew);

      final read = (await repo.watchAll().first).single;
      expect(read, brew);
      expect(read.method, BrewMethod.pourOver);
    });

    test('only the required water is needed', () async {
      await repo.add(pourOver('p'));

      expect(
        (await repo.watchAll().first).single.details,
        const PourOverDetails(waterG: 250),
      );
    });

    test('leaves the espresso columns empty', () async {
      await repo.add(pourOver('p'));

      final row = await db.select(db.brews).getSingle();
      expect(row.method, BrewMethod.pourOver);
      expect(row.yieldG, isNull);
      expect(row.shotTimeS, isNull);
      expect(row.pressureBar, isNull);
      expect(row.preinfusionS, isNull);
    });

    test('an espresso leaves the pour-over columns empty', () async {
      await repo.add(
        Brew(
          id: 'e',
          brewedAt: DateTime(2026, 12, 1, 8),
          doseG: 18,
          details: const EspressoDetails(yieldG: 36, shotTimeS: 28),
        ),
      );

      final row = await db.select(db.brews).getSingle();
      expect(row.method, BrewMethod.espresso);
      expect(row.waterG, isNull);
      expect(row.bloomWaterG, isNull);
      expect(row.bloomS, isNull);
      expect(row.pours, isNull);
      expect(row.totalTimeS, isNull);
    });

    test('lists alongside espresso shots, newest first', () async {
      await repo.add(_brew('older', DateTime(2026, 12, 1, 7)));
      await repo.add(pourOver('newer'));

      expect((await repo.getAll()).map((b) => b.method), [
        BrewMethod.pourOver,
        BrewMethod.espresso,
      ]);
    });

    test('an edit can change its details', () async {
      await repo.add(pourOver('p'));
      final edited = pourOver(
        'p',
        details: const PourOverDetails(waterG: 300, pours: 4),
      );

      await repo.update(edited);

      expect((await repo.watchAll().first).single, edited);
    });

    test('an edit can clear an optional detail', () async {
      await repo.add(
        pourOver('p', details: const PourOverDetails(waterG: 250, pours: 3)),
      );

      await repo.update(pourOver('p'));

      expect((await repo.watchAll().first).single.pourOver!.pours, isNull);
    });

    test(
      'turning a shot into a pour-over clears its espresso values',
      () async {
        await repo.add(
          Brew(
            id: 'a',
            brewedAt: DateTime(2026, 12, 1, 8),
            doseG: 18,
            details: const EspressoDetails(
              yieldG: 36,
              shotTimeS: 28,
              pressureBar: 9,
              preinfusionS: 6,
            ),
          ),
        );

        await repo.update(pourOver('a'));

        final row = await db.select(db.brews).getSingle();
        expect(row.method, BrewMethod.pourOver);
        expect(row.waterG, 250);
        expect(row.yieldG, isNull);
        expect(row.shotTimeS, isNull);
        expect(row.pressureBar, isNull);
        expect(row.preinfusionS, isNull);
      },
    );

    test(
      'turning a pour-over into a shot clears its pour-over values',
      () async {
        await repo.add(
          pourOver(
            'p',
            details: const PourOverDetails(
              waterG: 250,
              bloomWaterG: 45,
              bloomS: 40,
              pours: 3,
              totalTimeS: 190,
            ),
          ),
        );
        final shot = _brew('p', DateTime(2026, 12, 1, 8));

        await repo.update(shot);

        expect((await repo.watchAll().first).single, shot);
        final row = await db.select(db.brews).getSingle();
        expect(row.waterG, isNull);
        expect(row.bloomWaterG, isNull);
        expect(row.bloomS, isNull);
        expect(row.pours, isNull);
        expect(row.totalTimeS, isNull);
      },
    );

    test('can be deleted and restored like a shot', () async {
      await repo.add(pourOver('p'));

      await repo.delete('p');
      expect(await repo.watchAll().first, isEmpty);

      await repo.restore('p');
      expect((await repo.watchAll().first).single, pourOver('p'));
    });
  });

  // Replaces tea step 2's "a tea, before the tea columns exist" group: since
  // database v9 a tea can be stored.
  group('tea', () {
    Brew tea(String id, {TeaDetails? details, String? teaId = 'tea-1'}) => Brew(
      id: id,
      brewedAt: DateTime(2026, 12, 1, 16),
      doseG: 2.5,
      details:
          details ??
          const TeaDetails(
            waterG: 250,
            steepS: 180,
            vessel: Vessel.teapot,
            additions: [TeaAddition.milk, TeaAddition.honey],
          ),
      waterTempC: 95,
      teaId: teaId,
    );

    test('is stored and read back with every tea value', () async {
      await repo.add(tea('t'));

      expect(await repo.watchAll().first, [tea('t')]);
    });

    test('keeps the order of the additions', () async {
      await repo.add(
        tea(
          't',
          details: const TeaDetails(
            waterG: 250,
            additions: [TeaAddition.sugar, TeaAddition.lemon],
          ),
        ),
      );

      expect((await repo.watchAll().first).single.tea!.additions, [
        TeaAddition.sugar,
        TeaAddition.lemon,
      ]);
    });

    test('with only the water and no tea chosen', () async {
      final bare = tea(
        't',
        details: const TeaDetails(waterG: 300),
        teaId: null,
      );
      await repo.add(bare);

      final saved = (await repo.watchAll().first).single;
      expect(saved, bare);
      expect(saved.tea!.additions, isEmpty);
      expect(saved.teaId, isNull);
    });

    test('keeps its water in the shared water column', () async {
      await repo.add(tea('t'));

      final row = await db.select(db.brews).getSingle();
      expect(row.method, BrewMethod.tea);
      expect(row.waterG, 250);
      expect(row.yieldG, isNull);
      expect(row.bloomS, isNull);
    });

    test('an edit can change the steep and clear the additions', () async {
      await repo.add(tea('t'));
      final edited = tea(
        't',
        details: const TeaDetails(waterG: 250, steepS: 240),
      );

      await repo.update(edited);

      expect((await repo.watchAll().first).single, edited);
    });

    test('turning a tea into a shot clears the tea values', () async {
      await repo.add(tea('t'));

      await repo.update(_brew('t', DateTime(2026, 12, 1, 16)));

      final row = await db.select(db.brews).getSingle();
      expect(row.method, BrewMethod.espresso);
      expect(row.waterG, isNull);
      expect(row.steepS, isNull);
      expect(row.vessel, isNull);
      expect(row.additions, isEmpty);
      expect(row.teaId, isNull);
    });

    test(
      'turning a pour-over into a tea clears the pour-over values',
      () async {
        await repo.add(
          Brew(
            id: 'p',
            brewedAt: DateTime(2026, 12, 1, 9),
            doseG: 15,
            details: const PourOverDetails(
              waterG: 250,
              bloomWaterG: 45,
              bloomS: 40,
              pours: 3,
              totalTimeS: 190,
            ),
          ),
        );

        await repo.update(tea('p'));

        final row = await db.select(db.brews).getSingle();
        expect(row.method, BrewMethod.tea);
        expect(row.waterG, 250);
        expect(row.bloomWaterG, isNull);
        expect(row.bloomS, isNull);
        expect(row.pours, isNull);
        expect(row.totalTimeS, isNull);
        expect((await repo.watchAll().first).single, tea('p'));
      },
    );

    test('sits in the list with coffee, newest first', () async {
      await repo.add(_brew('shot', DateTime(2026, 12, 1, 8)));
      await repo.add(tea('t'));

      expect((await repo.watchAll().first).map((b) => b.id), ['t', 'shot']);
    });

    test('can be deleted and restored like a shot', () async {
      await repo.add(tea('t'));

      await repo.delete('t');
      expect(await repo.watchAll().first, isEmpty);

      await repo.restore('t');
      expect(await repo.watchAll().first, [tea('t')]);
    });
  });

  group('gongfu', () {
    Brew session(String id, {GongfuDetails? details}) => Brew(
      id: id,
      brewedAt: DateTime(2026, 12, 3, 15),
      doseG: 5,
      details:
          details ??
          const GongfuDetails(
            vesselMl: 100,
            rinse: true,
            steeps: [
              Steep(seconds: 10),
              Steep(seconds: 15, note: 'opening up'),
              Steep(seconds: 20),
            ],
          ),
      waterTempC: 98,
      teaId: 'tea-1',
    );

    test('is stored and read back with every gongfu value', () async {
      await repo.add(session('g'));

      expect(await repo.watchAll().first, [session('g')]);
    });

    test('keeps the vessel size in the shared water column', () async {
      await repo.add(session('g'));

      final row = await db.select(db.brews).getSingle();
      expect(row.method, BrewMethod.gongfu);
      expect(row.waterG, 100);
      expect(row.rinse, isTrue);
      expect(row.steepS, isNull);
      expect(row.yieldG, isNull);
    });

    test('a session with no rinse and no steeps yet', () async {
      final bare = session('g', details: const GongfuDetails(vesselMl: 80));
      await repo.add(bare);

      final saved = (await repo.watchAll().first).single;
      expect(saved, bare);
      expect(saved.gongfu!.rinse, isFalse);
      expect(saved.gongfu!.steeps, isEmpty);
    });

    test('an edit can add a steep and drop the rinse', () async {
      await repo.add(session('g'));
      final edited = session(
        'g',
        details: const GongfuDetails(
          vesselMl: 100,
          steeps: [
            Steep(seconds: 10),
            Steep(seconds: 15, note: 'opening up'),
            Steep(seconds: 20),
            Steep(seconds: 30, note: 'fading'),
          ],
        ),
      );

      await repo.update(edited);

      expect((await repo.watchAll().first).single, edited);
    });

    test(
      'turning a session into a western tea clears the gongfu values',
      () async {
        await repo.add(session('g'));
        final western = session('g')
            .copyWith(details: const TeaDetails(waterG: 250, steepS: 180));

        await repo.update(western);

        final row = await db.select(db.brews).getSingle();
        expect(row.method, BrewMethod.tea);
        expect(row.rinse, isNull);
        expect(row.steeps, isEmpty);
        expect((await repo.watchAll().first).single, western);
      },
    );

    test('other brews store no rinse and no steeps', () async {
      await repo.add(_brew('shot', DateTime(2026, 12, 1, 8)));

      final row = await db.select(db.brews).getSingle();
      expect(row.rinse, isNull);
      expect(row.steeps, isEmpty);
    });
  });

  group('drip', () {
    Brew drip(String id, {DripDetails? details}) => Brew(
      id: id,
      brewedAt: DateTime(2026, 12, 4, 7),
      doseG: 30,
      details:
          details ??
          const DripDetails(
            waterG: 500,
            brewTimeS: 330,
            machine: 'Moccamaster',
          ),
      grindSetting: 'medium',
      waterTempC: 94,
      beanId: 'bean-1',
    );

    test('is stored and read back with every drip value', () async {
      await repo.add(drip('d'));

      expect(await repo.watchAll().first, [drip('d')]);
    });

    test('keeps water and brew time in the shared pour-over columns', () async {
      await repo.add(drip('d'));

      final row = await db.select(db.brews).getSingle();
      expect(row.method, BrewMethod.drip);
      expect(row.waterG, 500);
      expect(row.totalTimeS, 330);
      expect(row.machine, 'Moccamaster');
      expect(row.bloomWaterG, isNull);
      expect(row.pours, isNull);
      expect(row.yieldG, isNull);
    });

    test('a drip brew with only water', () async {
      final bare = drip('d', details: const DripDetails(waterG: 750));
      await repo.add(bare);

      final saved = (await repo.watchAll().first).single;
      expect(saved, bare);
      expect(saved.drip!.brewTimeS, isNull);
      expect(saved.drip!.machine, isNull);
    });

    test('an edit can clear the machine and brew time', () async {
      await repo.add(drip('d'));
      final edited = drip('d', details: const DripDetails(waterG: 500));

      await repo.update(edited);

      final row = await db.select(db.brews).getSingle();
      expect(row.machine, isNull);
      expect(row.totalTimeS, isNull);
      expect((await repo.watchAll().first).single, edited);
    });

    test('turning a drip brew into a pour-over clears the machine', () async {
      await repo.add(drip('d'));
      final pourOver = drip(
        'd',
      ).copyWith(details: const PourOverDetails(waterG: 500, totalTimeS: 240));

      await repo.update(pourOver);

      final row = await db.select(db.brews).getSingle();
      expect(row.method, BrewMethod.pourOver);
      expect(row.machine, isNull);
      expect(row.totalTimeS, 240);
      expect((await repo.watchAll().first).single, pourOver);
    });

    test('other brews store no machine', () async {
      await repo.add(_brew('shot', DateTime(2026, 12, 1, 8)));

      final row = await db.select(db.brews).getSingle();
      expect(row.machine, isNull);
    });
  });

  group('the table refuses half-written brews', () {
    Future<void> insertRaw(String method, {double? yieldG, double? waterG}) =>
        db
            .into(db.brews)
            .insert(
              BrewsCompanion.insert(
                id: 'x',
                brewedAt: DateTime(2026, 12, 1),
                doseG: 18,
                method: Value(BrewMethod.values.byName(method)),
                yieldG: Value(yieldG),
                waterG: Value(waterG),
                createdAt: DateTime(2026, 12, 1),
                updatedAt: DateTime(2026, 12, 1),
              ),
            );

    test('an espresso without a yield', () async {
      await expectLater(insertRaw('espresso'), throwsA(anything));
      expect(await db.select(db.brews).get(), isEmpty);
    });

    test('a pour-over without water', () async {
      await expectLater(insertRaw('pourOver', yieldG: 36), throwsA(anything));
      expect(await db.select(db.brews).get(), isEmpty);
    });

    test('a tea without water', () async {
      await expectLater(insertRaw('tea', yieldG: 36), throwsA(anything));
      expect(await db.select(db.brews).get(), isEmpty);
    });

    test('a gongfu session without a vessel size', () async {
      await expectLater(insertRaw('gongfu', yieldG: 36), throwsA(anything));
      expect(await db.select(db.brews).get(), isEmpty);
    });

    test('a drip brew without water', () async {
      await expectLater(insertRaw('drip', yieldG: 36), throwsA(anything));
      expect(await db.select(db.brews).get(), isEmpty);
    });

    test('but takes each with its main value', () async {
      await insertRaw('espresso', yieldG: 36);
      await db.delete(db.brews).go();
      await insertRaw('pourOver', waterG: 250);
      await db.delete(db.brews).go();
      await insertRaw('tea', waterG: 250);
      await db.delete(db.brews).go();
      await insertRaw('gongfu', waterG: 100);
      await db.delete(db.brews).go();
      await insertRaw('drip', waterG: 500);

      expect(await db.select(db.brews).get(), hasLength(1));
    });

    test('a row with no method given is an espresso', () async {
      await db
          .into(db.brews)
          .insert(
            BrewsCompanion.insert(
              id: 'x',
              brewedAt: DateTime(2026, 12, 1),
              doseG: 18,
              yieldG: const Value(36),
              createdAt: DateTime(2026, 12, 1),
              updatedAt: DateTime(2026, 12, 1),
            ),
          );

      expect(
        (await db.select(db.brews).getSingle()).method,
        BrewMethod.espresso,
      );
    });
  });

  group('delete', () {
    test('hides the brew from the list', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));
      await repo.add(_brew('b', DateTime(2026, 12, 1, 9)));

      await repo.delete('a');

      final ids = (await repo.watchAll().first).map((b) => b.id);
      expect(ids, ['b']);
    });

    test('keeps the row and records when it was deleted', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));

      await repo.delete('a');

      final row = await db.select(db.brews).getSingle();
      expect(row.id, 'a');
      expect(row.deletedAt, DateTime(2026, 12, 1, 12, 2));
      expect(row.updatedAt, DateTime(2026, 12, 1, 12, 2));
      expect(row.createdAt, DateTime(2026, 12, 1, 12, 1));
    });

    test('does nothing for an unknown id', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));

      await repo.delete('missing');

      expect(await repo.watchAll().first, hasLength(1));
    });

    test('deleting twice keeps the first deletion time', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));

      await repo.delete('a');
      await repo.delete('a');

      final row = await db.select(db.brews).getSingle();
      expect(row.deletedAt, DateTime(2026, 12, 1, 12, 2));
    });
  });

  group('watchById', () {
    test('emits the brew', () async {
      final brew = _brew('a', DateTime(2026, 12, 1, 8));
      await repo.add(brew);

      expect(await repo.watchById('a').first, brew);
    });

    test('emits null for an unknown id', () async {
      expect(await repo.watchById('missing').first, isNull);
    });

    test(
      'emits null once the brew is deleted, and it again after restore',
      () async {
        final brew = _brew('a', DateTime(2026, 12, 1, 8));
        await repo.add(brew);

        final emissions = expectLater(
          repo.watchById('a'),
          emitsInOrder([brew, isNull, brew]),
        );
        await Future<void>.delayed(Duration.zero);
        await repo.delete('a');
        await Future<void>.delayed(Duration.zero);
        await repo.restore('a');

        await emissions;
      },
    );

    test('emits again after an update', () async {
      final brew = _brew('a', DateTime(2026, 12, 1, 8));
      await repo.add(brew);
      final changed = brew.copyWith(doseG: 19);

      final emissions = expectLater(
        repo.watchById('a'),
        emitsInOrder([brew, changed]),
      );
      await Future<void>.delayed(Duration.zero);
      await repo.update(changed);

      await emissions;
    });

    test('ignores other brews', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));
      await repo.add(_brew('b', DateTime(2026, 12, 1, 9)));

      expect((await repo.watchById('b').first)?.id, 'b');
    });
  });

  group('update', () {
    final full = Brew(
      id: 'a',
      brewedAt: DateTime(2026, 12, 1, 8),
      doseG: 18,
      details: EspressoDetails(
        yieldG: 36,
        shotTimeS: 28,
        pressureBar: 9,
        preinfusionS: 6,
      ),
      grindSetting: '14',
      waterTempC: 93,
      rating: 8,
      taste: Taste.balanced,
      notes: 'Sweet',
    );

    test('replaces every field', () async {
      await repo.add(full);
      final changed = Brew(
        id: 'a',
        brewedAt: DateTime(2026, 12, 2, 7),
        doseG: 19.5,
        details: EspressoDetails(
          yieldG: 41,
          shotTimeS: 31,
          pressureBar: 8,
          preinfusionS: 4,
        ),
        grindSetting: '12',
        waterTempC: 94.5,
        rating: 6.5,
        taste: Taste.sour,
        notes: 'Thin',
      );

      await repo.update(changed);

      expect(await repo.watchAll().first, [changed]);
    });

    test('can change which bean a shot used', () async {
      await repo.add(full.copyWith(beanId: 'bean-1'));

      await repo.update(full.copyWith(beanId: 'bean-2'));

      expect((await repo.watchAll().first).single.beanId, 'bean-2');
    });

    test('can take the bean off a shot', () async {
      await repo.add(full.copyWith(beanId: 'bean-1'));

      await repo.update(full);

      expect((await repo.watchAll().first).single.beanId, isNull);
    });

    test('clears optional fields that are now null', () async {
      await repo.add(full);

      await repo.update(
        Brew(
          id: 'a',
          brewedAt: full.brewedAt,
          doseG: 18,
          details: EspressoDetails(yieldG: 36),
        ),
      );

      final stored = (await repo.watchAll().first).single;
      expect(stored.espresso!.shotTimeS, isNull);
      expect(stored.grindSetting, isNull);
      expect(stored.waterTempC, isNull);
      expect(stored.espresso!.pressureBar, isNull);
      expect(stored.espresso!.preinfusionS, isNull);
      expect(stored.rating, isNull);
      expect(stored.taste, isNull);
      expect(stored.notes, isNull);
    });

    test('keeps the creation time and bumps the update time', () async {
      await repo.add(full);

      await repo.update(full.copyWith(doseG: 19));

      final row = await db.select(db.brews).getSingle();
      expect(row.createdAt, DateTime(2026, 12, 1, 12, 1));
      expect(row.updatedAt, DateTime(2026, 12, 1, 12, 2));
      expect(row.deletedAt, isNull);
    });

    test('moves the brew in the list when its time changes', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));
      await repo.add(_brew('b', DateTime(2026, 12, 1, 9)));

      await repo.update(_brew('a', DateTime(2026, 12, 1, 10)));

      final ids = (await repo.watchAll().first).map((b) => b.id);
      expect(ids, ['a', 'b']);
    });

    test('leaves other brews alone', () async {
      final other = _brew('b', DateTime(2026, 12, 1, 9));
      await repo.add(full);
      await repo.add(other);

      await repo.update(full.copyWith(doseG: 19));

      expect((await repo.watchById('b').first), other);
    });

    test('throws for an unknown id', () async {
      await expectLater(
        repo.update(_brew('missing', DateTime(2026, 12, 1, 8))),
        throwsStateError,
      );
    });

    test('throws for a deleted brew and does not bring it back', () async {
      await repo.add(full);
      await repo.delete('a');

      await expectLater(
        repo.update(full.copyWith(doseG: 19)),
        throwsStateError,
      );
      expect(await repo.watchAll().first, isEmpty);
    });
  });

  group('restore', () {
    test('brings a deleted brew back in its place', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));
      await repo.add(_brew('b', DateTime(2026, 12, 1, 9)));
      await repo.delete('b');

      await repo.restore('b');

      final ids = (await repo.watchAll().first).map((b) => b.id);
      expect(ids, ['b', 'a']);
    });

    test('clears the deletion time and bumps the update time', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));
      await repo.delete('a');

      await repo.restore('a');

      final row = await db.select(db.brews).getSingle();
      expect(row.deletedAt, isNull);
      expect(row.updatedAt, DateTime(2026, 12, 1, 12, 3));
    });

    test('does nothing for a brew that is not deleted', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));

      await repo.restore('a');

      final row = await db.select(db.brews).getSingle();
      expect(row.updatedAt, DateTime(2026, 12, 1, 12, 1));
      expect(await repo.watchAll().first, hasLength(1));
    });

    test('does nothing for an unknown id', () async {
      await repo.restore('missing');
      expect(await repo.watchAll().first, isEmpty);
    });

    test('a restored brew can be deleted again', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));
      await repo.delete('a');
      await repo.restore('a');

      await repo.delete('a');

      expect(await repo.watchAll().first, isEmpty);
    });
  });

  group('purgeDeletedBefore', () {
    /// A repository whose clock we set directly, to date deletions.
    DriftBrewRepository repoAt(DateTime Function() now) =>
        DriftBrewRepository(db, now: now);

    Future<List<String>> storedIds() async =>
        (await db.select(db.brews).get()).map((r) => r.id).toList()..sort();

    test('removes brews deleted before the cutoff', () async {
      var t = DateTime(2026, 10, 1);
      final r = repoAt(() => t);
      await r.add(_brew('old', DateTime(2026, 9, 30)));
      t = DateTime(2026, 10, 2);
      await r.delete('old');

      final removed = await r.purgeDeletedBefore(DateTime(2026, 11, 1));

      expect(removed, 1);
      expect(await storedIds(), isEmpty);
    });

    test('keeps brews deleted at or after the cutoff', () async {
      var t = DateTime(2026, 10, 1);
      final r = repoAt(() => t);
      await r.add(_brew('recent', DateTime(2026, 9, 30)));
      await r.add(_brew('exact', DateTime(2026, 9, 30)));
      t = DateTime(2026, 11, 1);
      await r.delete('exact');
      t = DateTime(2026, 11, 5);
      await r.delete('recent');

      final removed = await r.purgeDeletedBefore(DateTime(2026, 11, 1));

      expect(removed, 0, reason: 'cutoff is exclusive');
      expect(await storedIds(), ['exact', 'recent']);
    });

    test('never touches live brews, however old', () async {
      await repo.add(_brew('live', DateTime(2020, 1, 1)));

      final removed = await repo.purgeDeletedBefore(DateTime(2100));

      expect(removed, 0);
      expect(await storedIds(), ['live']);
      expect((await repo.watchAll().first).map((b) => b.id), ['live']);
    });

    test('removes only the expired ones when there is a mix', () async {
      var t = DateTime(2026, 10, 1);
      final r = repoAt(() => t);
      for (final id in ['live', 'expired', 'recent']) {
        await r.add(_brew(id, DateTime(2026, 9, 1)));
      }
      t = DateTime(2026, 10, 10);
      await r.delete('expired');
      t = DateTime(2026, 11, 20);
      await r.delete('recent');

      final removed = await r.purgeDeletedBefore(DateTime(2026, 11, 1));

      expect(removed, 1);
      expect(await storedIds(), ['live', 'recent']);
    });

    test('returns 0 when there is nothing to purge', () async {
      expect(await repo.purgeDeletedBefore(DateTime(2100)), 0);
    });

    test('a purged brew cannot be restored', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1)));
      await repo.delete('a');
      await repo.purgeDeletedBefore(DateTime(2100));

      await repo.restore('a');

      expect(await storedIds(), isEmpty);
      expect(await repo.watchAll().first, isEmpty);
    });

    test('a purged id can be used again', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1)));
      await repo.delete('a');
      await repo.purgeDeletedBefore(DateTime(2100));

      await repo.add(_brew('a', DateTime(2026, 12, 2)));

      expect((await repo.watchAll().first).single.id, 'a');
    });

    test(
      'a deleted brew that is not yet expired can still be restored',
      () async {
        await repo.add(_brew('a', DateTime(2026, 12, 1)));
        await repo.delete('a');

        await repo.purgeDeletedBefore(DateTime(2000));
        await repo.restore('a');

        expect((await repo.watchAll().first).single.id, 'a');
      },
    );
  });

  group('bag shares', () {
    Brew shot(String id, List<BagShare> shares) => Brew(
      id: id,
      brewedAt: DateTime(2026, 12, 1, 8),
      doseG: 18,
      details: EspressoDetails(yieldG: 36),
      beanId: 'bean-1',
      bagShares: shares,
    );

    test('a shot with no shares comes back with none', () async {
      await repo.add(shot('a', const []));

      expect((await repo.watchAll().first).single.bagShares, isEmpty);
    });

    test('a shot split across bags keeps each share, in order', () async {
      const shares = [
        BagShare(bagId: 'old', grams: 10),
        BagShare(bagId: 'new', grams: 8),
      ];
      await repo.add(shot('a', shares));

      expect((await repo.watchAll().first).single.bagShares, shares);
    });

    test('update replaces the shares', () async {
      await repo.add(shot('a', const [BagShare(bagId: 'old', grams: 18)]));

      await repo.update(
        shot('a', const [
          BagShare(bagId: 'old', grams: 10),
          BagShare(bagId: 'new', grams: 8),
        ]),
      );

      expect((await repo.watchAll().first).single.bagShares, const [
        BagShare(bagId: 'old', grams: 10),
        BagShare(bagId: 'new', grams: 8),
      ]);
    });

    test('update can clear the shares', () async {
      await repo.add(shot('a', const [BagShare(bagId: 'old', grams: 18)]));

      await repo.update(shot('a', const []));

      expect((await repo.watchAll().first).single.bagShares, isEmpty);
    });

    test('a deleted and restored shot keeps its shares', () async {
      const shares = [BagShare(bagId: 'old', grams: 18)];
      await repo.add(shot('a', shares));

      await repo.delete('a');
      await repo.restore('a');

      expect((await repo.watchAll().first).single.bagShares, shares);
    });
  });

  group('getAll', () {
    test('is empty when there are no brews', () async {
      expect(await repo.getAll(), isEmpty);
    });

    test('returns every live brew, newest first', () async {
      await repo.add(_brew('old', DateTime(2026, 11, 29, 8)));
      await repo.add(_brew('new', DateTime(2026, 12, 1, 8)));
      await repo.add(_brew('mid', DateTime(2026, 11, 30, 8)));

      expect((await repo.getAll()).map((b) => b.id), ['new', 'mid', 'old']);
    });

    test('leaves out deleted brews', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));
      await repo.add(_brew('b', DateTime(2026, 12, 1, 9)));
      await repo.delete('a');

      expect((await repo.getAll()).map((b) => b.id), ['b']);
    });

    test('returns every field, including the bag shares', () async {
      final brew = Brew(
        id: 'a',
        brewedAt: DateTime(2026, 12, 1, 8),
        doseG: 18,
        details: EspressoDetails(yieldG: 36),
        beanId: 'bean',
        bagShares: const [
          BagShare(bagId: 'old', grams: 10),
          BagShare(bagId: 'new', grams: 8),
        ],
      );
      await repo.add(brew);

      expect(await repo.getAll(), [brew]);
    });

    test('agrees with the live list', () async {
      await repo.add(_brew('a', DateTime(2026, 12, 1, 8)));
      await repo.add(_brew('b', DateTime(2026, 12, 1, 9)));

      expect(await repo.getAll(), await repo.watchAll().first);
    });
  });

  group('based on another shot', () {
    Brew shot(String id, {String? basedOn}) => Brew(
      id: id,
      brewedAt: DateTime(2026, 12, 1, 8),
      doseG: 18,
      details: EspressoDetails(yieldG: 36),
      basedOnBrewId: basedOn,
    );

    test('a shot that is not a repeat comes back with none', () async {
      await repo.add(shot('a'));

      expect((await repo.watchAll().first).single.basedOnBrewId, isNull);
    });

    test('a repeat remembers the shot it came from', () async {
      await repo.add(shot('a'));
      await repo.add(shot('b', basedOn: 'a'));

      final b = (await repo.getAll()).firstWhere((s) => s.id == 'b');
      expect(b.basedOnBrewId, 'a');
    });

    test('keeps the link after the original shot is deleted', () async {
      await repo.add(shot('a'));
      await repo.add(shot('b', basedOn: 'a'));

      await repo.delete('a');

      final b = (await repo.getAll()).single;
      expect(b.basedOnBrewId, 'a');
    });

    test('update keeps or changes the link', () async {
      await repo.add(shot('b', basedOn: 'a'));

      await repo.update(shot('b', basedOn: 'a'));
      expect((await repo.getAll()).single.basedOnBrewId, 'a');

      await repo.update(shot('b', basedOn: 'other'));
      expect((await repo.getAll()).single.basedOnBrewId, 'other');

      await repo.update(shot('b'));
      expect((await repo.getAll()).single.basedOnBrewId, isNull);
    });
  });

  group('flavors', () {
    Brew shot(String id, List<FlavorTag> flavors) => Brew(
      id: id,
      brewedAt: DateTime(2026, 12, 1, 8),
      doseG: 18,
      details: EspressoDetails(yieldG: 36),
      flavors: flavors,
    );

    test('a shot with none comes back with none', () async {
      await repo.add(shot('a', const []));

      expect((await repo.getAll()).single.flavors, isEmpty);
    });

    test('tags come back in the order they were saved', () async {
      await repo.add(shot('a', const [FlavorTag.honey, FlavorTag.citrus]));

      expect((await repo.getAll()).single.flavors, [
        FlavorTag.honey,
        FlavorTag.citrus,
      ]);
    });

    test('update changes and clears the tags', () async {
      await repo.add(shot('a', const [FlavorTag.honey]));

      await repo.update(shot('a', const [FlavorTag.berry, FlavorTag.floral]));
      expect((await repo.getAll()).single.flavors, [
        FlavorTag.berry,
        FlavorTag.floral,
      ]);

      await repo.update(shot('a', const []));
      expect((await repo.getAll()).single.flavors, isEmpty);
    });
  });
}
