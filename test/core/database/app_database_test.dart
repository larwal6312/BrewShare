import 'package:brewshare/core/database/app_database.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/drift_brew_repository.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// The brews table exactly as version 1 of the app created it.
const _v1BrewsTable =
    'CREATE TABLE "brews" ("id" TEXT NOT NULL, "brewed_at" INTEGER NOT NULL, '
    '"dose_g" REAL NOT NULL, "yield_g" REAL NOT NULL, "shot_time_s" INTEGER NULL, '
    '"grind_setting" TEXT NULL, "water_temp_c" REAL NULL, "pressure_bar" REAL NULL, '
    '"preinfusion_s" INTEGER NULL, "rating" REAL NULL, "taste" TEXT NULL, '
    '"notes" TEXT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
    '"deleted_at" INTEGER NULL, PRIMARY KEY ("id"))';

/// The beans table exactly as versions 2 and 3 of the app created it: the
/// roast date and size lived on the bean itself.
const _v2BeansTable =
    'CREATE TABLE "beans" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, '
    '"roaster" TEXT NULL, "origin" TEXT NULL, "roast_level" TEXT NULL, '
    '"roast_date" INTEGER NULL, "amount_g" REAL NULL, "remaining_g" REAL NULL, '
    '"created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
    '"deleted_at" INTEGER NULL, PRIMARY KEY ("id"))';

/// Beans and bags exactly as version 4 of the app created them.
const _v4BeansTable =
    'CREATE TABLE "beans" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, '
    '"roaster" TEXT NULL, "origin" TEXT NULL, "roast_level" TEXT NULL, '
    '"created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
    '"deleted_at" INTEGER NULL, PRIMARY KEY ("id"))';
const _v4BagsTable =
    'CREATE TABLE "bags" ("id" TEXT NOT NULL, "bean_id" TEXT NOT NULL, '
    '"roast_date" INTEGER NULL, "size_g" REAL NULL, "created_at" INTEGER NOT NULL, '
    '"updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, PRIMARY KEY ("id"))';

/// The brews table exactly as version 5 of the app created it.
const _v5BrewsTable =
    'CREATE TABLE "brews" ("id" TEXT NOT NULL, "brewed_at" INTEGER NOT NULL, '
    '"dose_g" REAL NOT NULL, "yield_g" REAL NOT NULL, "shot_time_s" INTEGER NULL, '
    '"grind_setting" TEXT NULL, "water_temp_c" REAL NULL, "pressure_bar" REAL NULL, '
    '"preinfusion_s" INTEGER NULL, "rating" REAL NULL, "taste" TEXT NULL, '
    '"notes" TEXT NULL, "bean_id" TEXT NULL, '
    '"bag_shares" TEXT NOT NULL DEFAULT \'[]\', "created_at" INTEGER NOT NULL, '
    '"updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, PRIMARY KEY ("id"))';

/// The brews table exactly as version 6 of the app created it.
final _v6BrewsTable = _v5BrewsTable.replaceFirst(
  '"updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, PRIMARY KEY ("id"))',
  '"based_on_brew_id" TEXT NULL, "updated_at" INTEGER NOT NULL, '
      '"deleted_at" INTEGER NULL, PRIMARY KEY ("id"))',
);

/// The brews table exactly as version 7 of the app created it.
final _v7BrewsTable = _v6BrewsTable.replaceFirst(
  '"based_on_brew_id" TEXT NULL,',
  '"based_on_brew_id" TEXT NULL, "flavors" TEXT NOT NULL DEFAULT \'[]\',',
);

/// The brews table as it looks on a phone that reached version 7 through
/// upgrades (copied from the emulator): columns added later sit at the end,
/// in a different order from a fresh install.
const _v7UpgradedBrewsTable =
    'CREATE TABLE "brews" ("id" TEXT NOT NULL, "brewed_at" INTEGER NOT NULL, '
    '"dose_g" REAL NOT NULL, "yield_g" REAL NOT NULL, "shot_time_s" INTEGER NULL, '
    '"grind_setting" TEXT NULL, "water_temp_c" REAL NULL, "pressure_bar" REAL NULL, '
    '"preinfusion_s" INTEGER NULL, "rating" REAL NULL, "taste" TEXT NULL, '
    '"notes" TEXT NULL, "bean_id" TEXT NULL, '
    '"bag_shares" TEXT NOT NULL DEFAULT \'[]\', "created_at" INTEGER NOT NULL, '
    '"updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, '
    '"based_on_brew_id" TEXT NULL, "flavors" TEXT NOT NULL DEFAULT \'[]\', '
    'PRIMARY KEY ("id"))';

/// The columns version 8 adds to brews.
const _v8Columns = [
  'method',
  'water_g',
  'bloom_water_g',
  'bloom_s',
  'pours',
  'total_time_s',
];

/// The brews table exactly as version 8 of the app left it. Version 8 ended
/// with a rebuild of the table, so a fresh install and an upgraded phone have
/// the same layout (this was dumped from the version 8 code on `main`).
const _v8BrewsTable =
    'CREATE TABLE "brews" ("id" TEXT NOT NULL, "brewed_at" INTEGER NOT NULL, '
    '"dose_g" REAL NOT NULL, "method" TEXT NOT NULL DEFAULT \'espresso\', '
    '"yield_g" REAL NULL, "shot_time_s" INTEGER NULL, "grind_setting" TEXT NULL, '
    '"water_temp_c" REAL NULL, "pressure_bar" REAL NULL, '
    '"preinfusion_s" INTEGER NULL, "water_g" REAL NULL, "bloom_water_g" REAL NULL, '
    '"bloom_s" INTEGER NULL, "pours" INTEGER NULL, "total_time_s" INTEGER NULL, '
    '"rating" REAL NULL, "taste" TEXT NULL, "notes" TEXT NULL, '
    '"bean_id" TEXT NULL, "bag_shares" TEXT NOT NULL DEFAULT \'[]\', '
    '"based_on_brew_id" TEXT NULL, "flavors" TEXT NOT NULL DEFAULT \'[]\', '
    '"created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
    '"deleted_at" INTEGER NULL, PRIMARY KEY ("id"), '
    "CHECK ((method = 'espresso' AND yield_g IS NOT NULL) OR "
    "(method = 'pourOver' AND water_g IS NOT NULL)))";

/// The columns version 9 adds to brews.
const _v9Columns = ['tea_id', 'steep_s', 'vessel', 'additions'];

/// The columns version 10 adds to brews.
const _v10Columns = ['rinse', 'steeps'];

/// The columns version 11 adds to brews.
const _v11Columns = ['machine'];

/// The columns version 12 adds to brews.
const _v12Columns = ['inverted'];

/// The columns version 13 adds to brews.
const _v13Columns = ['concentrate', 'dilution_g'];

/// The version a fresh install and every upgrade end at.
const _latest = 13;

/// The tables exactly as version 9 of the app left them. Version 9 ended with
/// a rebuild of brews, so a fresh install and an upgraded phone have the same
/// layout (dumped from the emulator's version 9 database).
const _v9BrewsTable =
    'CREATE TABLE "brews" ("id" TEXT NOT NULL, "brewed_at" INTEGER NOT NULL, '
    '"dose_g" REAL NOT NULL, "method" TEXT NOT NULL DEFAULT \'espresso\', '
    '"yield_g" REAL NULL, "shot_time_s" INTEGER NULL, "grind_setting" TEXT NULL, '
    '"water_temp_c" REAL NULL, "pressure_bar" REAL NULL, '
    '"preinfusion_s" INTEGER NULL, "water_g" REAL NULL, "bloom_water_g" REAL NULL, '
    '"bloom_s" INTEGER NULL, "pours" INTEGER NULL, "total_time_s" INTEGER NULL, '
    '"steep_s" INTEGER NULL, "vessel" TEXT NULL, '
    '"additions" TEXT NOT NULL DEFAULT \'[]\', "rating" REAL NULL, '
    '"taste" TEXT NULL, "notes" TEXT NULL, "bean_id" TEXT NULL, '
    '"tea_id" TEXT NULL, "bag_shares" TEXT NOT NULL DEFAULT \'[]\', '
    '"based_on_brew_id" TEXT NULL, "flavors" TEXT NOT NULL DEFAULT \'[]\', '
    '"created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
    '"deleted_at" INTEGER NULL, PRIMARY KEY ("id"), '
    "CHECK ((method = 'espresso' AND yield_g IS NOT NULL) OR "
    "(method = 'pourOver' AND water_g IS NOT NULL) OR "
    "(method = 'tea' AND water_g IS NOT NULL)))";

/// The brews table exactly as version 10 of the app left it (dumped from the
/// emulator's version 10 database). The other tables are as in version 9.
const _v10BrewsTable =
    'CREATE TABLE "brews" ("id" TEXT NOT NULL, "brewed_at" INTEGER NOT NULL, '
    '"dose_g" REAL NOT NULL, "method" TEXT NOT NULL DEFAULT \'espresso\', '
    '"yield_g" REAL NULL, "shot_time_s" INTEGER NULL, "grind_setting" TEXT NULL, '
    '"water_temp_c" REAL NULL, "pressure_bar" REAL NULL, '
    '"preinfusion_s" INTEGER NULL, "water_g" REAL NULL, "bloom_water_g" REAL NULL, '
    '"bloom_s" INTEGER NULL, "pours" INTEGER NULL, "total_time_s" INTEGER NULL, '
    '"steep_s" INTEGER NULL, "vessel" TEXT NULL, '
    '"additions" TEXT NOT NULL DEFAULT \'[]\', '
    '"rinse" INTEGER NULL CHECK ("rinse" IN (0, 1)), '
    '"steeps" TEXT NOT NULL DEFAULT \'[]\', "rating" REAL NULL, '
    '"taste" TEXT NULL, "notes" TEXT NULL, "bean_id" TEXT NULL, '
    '"tea_id" TEXT NULL, "bag_shares" TEXT NOT NULL DEFAULT \'[]\', '
    '"based_on_brew_id" TEXT NULL, "flavors" TEXT NOT NULL DEFAULT \'[]\', '
    '"created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, '
    '"deleted_at" INTEGER NULL, PRIMARY KEY ("id"), '
    "CHECK ((method = 'espresso' AND yield_g IS NOT NULL) OR "
    "(method = 'pourOver' AND water_g IS NOT NULL) OR "
    "(method = 'tea' AND water_g IS NOT NULL) OR "
    "(method = 'gongfu' AND water_g IS NOT NULL)))";

const _v9TeasTable =
    'CREATE TABLE "teas" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, '
    '"type" TEXT NULL, "vendor" TEXT NULL, "origin" TEXT NULL, '
    '"harvest_year" INTEGER NULL, "created_at" INTEGER NOT NULL, '
    '"updated_at" INTEGER NOT NULL, "deleted_at" INTEGER NULL, PRIMARY KEY ("id"))';

/// Whether [column] of [table] may hold null.
bool _nullable(Database raw, String table, String column) =>
    raw
        .select('PRAGMA table_info($table)')
        .firstWhere((row) => row['name'] == column)['notnull'] ==
    0;

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

List<String> _columns(Database raw, String table) => [
  for (final row in raw.select('PRAGMA table_info($table)'))
    row['name'] as String,
];

int _version(Database raw) =>
    raw.select('PRAGMA user_version').single.values.single! as int;

void main() {
  group('a new install', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('schema version is 13', () {
      expect(db.schemaVersion, 13);
      expect(_latest, 13);
    });

    test('starts with empty brews, beans, bags and teas tables', () async {
      expect(await db.select(db.brews).get(), isEmpty);
      expect(await db.select(db.beans).get(), isEmpty);
      expect(await db.select(db.bags).get(), isEmpty);
      expect(await db.select(db.teas).get(), isEmpty);
    });

    test('can store a tea brew and read it back', () async {
      final repo = DriftBrewRepository(db);
      final tea = Brew(
        id: 't',
        brewedAt: DateTime(2026, 12, 2, 16),
        doseG: 2.5,
        details: const TeaDetails(
          waterG: 250,
          steepS: 180,
          vessel: Vessel.teapot,
          additions: [TeaAddition.milk],
        ),
        teaId: 'tea-1',
      );

      await repo.add(tea);

      expect(await repo.getAll(), [tea]);
    });

    test('can store a gongfu session and read it back', () async {
      final repo = DriftBrewRepository(db);
      final session = Brew(
        id: 'g',
        brewedAt: DateTime(2026, 12, 3, 15),
        doseG: 5,
        details: const GongfuDetails(
          vesselMl: 100,
          rinse: true,
          steeps: [
            Steep(seconds: 10),
            Steep(seconds: 15, note: 'sweet'),
          ],
        ),
        teaId: 'tea-1',
      );

      await repo.add(session);

      expect(await repo.getAll(), [session]);
    });

    test('can store a drip brew and read it back', () async {
      final repo = DriftBrewRepository(db);
      final drip = Brew(
        id: 'd',
        brewedAt: DateTime(2026, 12, 4, 7),
        doseG: 30,
        details: const DripDetails(
          waterG: 500,
          brewTimeS: 330,
          machine: 'Moccamaster',
        ),
        beanId: 'bean-1',
      );

      await repo.add(drip);

      expect(await repo.getAll(), [drip]);
    });
  });

  group('upgrading from version 1', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      raw = sqlite3.openInMemory()
        ..execute(_v1BrewsTable)
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, shot_time_s, "
          "grind_setting, rating, taste, notes, created_at, updated_at) "
          "VALUES ('old-shot', 1796000000, 18.0, 36.0, 28, '14', 8.5, "
          "'balanced', 'Great crema', 1796000000, 1796000000)",
        )
        ..execute('PRAGMA user_version = 1');
      db = AppDatabase(NativeDatabase.opened(raw));
    });
    tearDown(() => db.close());

    test('keeps every existing shot untouched', () async {
      final rows = await db.select(db.brews).get();

      expect(rows, hasLength(1));
      expect(rows.single.id, 'old-shot');
      expect(rows.single.doseG, 18);
      expect(rows.single.yieldG, 36);
      expect(rows.single.shotTimeS, 28);
      expect(rows.single.grindSetting, '14');
      expect(rows.single.rating, 8.5);
      expect(rows.single.notes, 'Great crema');
      expect(rows.single.beanId, isNull);
      expect(rows.single.bagShares, isEmpty);
    });

    test('adds empty beans and bags tables that work', () async {
      expect(await db.select(db.beans).get(), isEmpty);
      expect(await db.select(db.bags).get(), isEmpty);

      await db
          .into(db.beans)
          .insert(
            BeansCompanion.insert(
              id: 'b1',
              name: 'Guji',
              roastLevel: const Value(RoastLevel.light),
              createdAt: DateTime(2026, 12, 1),
              updatedAt: DateTime(2026, 12, 1),
            ),
          );
      await db
          .into(db.bags)
          .insert(
            BagsCompanion.insert(
              id: 'g1',
              beanId: 'b1',
              sizeG: const Value(250),
              createdAt: DateTime(2026, 12, 1),
              updatedAt: DateTime(2026, 12, 1),
            ),
          );

      expect(
        (await db.select(db.beans).getSingle()).roastLevel,
        RoastLevel.light,
      );
      expect((await db.select(db.bags).getSingle()).sizeG, 250);
    });

    test('the new beans table has no roast date or size', () async {
      await db.select(db.beans).get();

      expect(_columns(raw, 'beans'), isNot(contains('roast_date')));
      expect(_columns(raw, 'beans'), isNot(contains('amount_g')));
    });

    test('ends up with the version 8, 9 and 10 brews columns', () async {
      await db.select(db.brews).get();

      expect(
        _columns(raw, 'brews'),
        containsAll([
          ..._v8Columns,
          ..._v9Columns,
          ..._v10Columns,
          ..._v11Columns,
          ..._v12Columns,
          ..._v13Columns,
        ]),
      );
      expect(_nullable(raw, 'brews', 'yield_g'), isTrue);
    });

    test('existing shots read back as espresso', () async {
      final shots = await DriftBrewRepository(db).getAll();

      expect(shots, isNotEmpty);
      expect(shots.map((s) => s.method).toSet(), {BrewMethod.espresso});
    });

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });
  });

  group('upgrading from version 2', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      raw = sqlite3.openInMemory()
        ..execute(_v1BrewsTable)
        ..execute(_v2BeansTable)
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, rating, notes, "
          "created_at, updated_at) VALUES ('old-shot', 1796000000, 18.0, 36.0, "
          "8.5, 'Great crema', 1796000000, 1796000000)",
        )
        ..execute(
          "INSERT INTO beans (id, name, roaster, origin, roast_level, roast_date, "
          "amount_g, remaining_g, created_at, updated_at) VALUES ('old-bean', "
          "'Guji', 'Onyx', 'Ethiopia', 'light', 1795000000, 250.0, 250.0, "
          "1796000000, 1796000001)",
        )
        ..execute('PRAGMA user_version = 2');
      db = AppDatabase(NativeDatabase.opened(raw));
    });
    tearDown(() => db.close());

    test('keeps existing shots, with no bean or bag', () async {
      final row = await db.select(db.brews).getSingle();

      expect(row.id, 'old-shot');
      expect(row.doseG, 18);
      expect(row.notes, 'Great crema');
      expect(row.beanId, isNull);
      expect(row.bagShares, isEmpty);
    });

    test(
      'keeps the bean with its name, roaster, origin and roast level',
      () async {
        final bean = await db.select(db.beans).getSingle();

        expect(bean.id, 'old-bean');
        expect(bean.name, 'Guji');
        expect(bean.roaster, 'Onyx');
        expect(bean.origin, 'Ethiopia');
        expect(bean.roastLevel, RoastLevel.light);
        expect(bean.createdAt.millisecondsSinceEpoch, 1796000000 * 1000);
      },
    );

    test('gives the bean one bag carrying its roast date and size', () async {
      final bag = await db.select(db.bags).getSingle();

      expect(bag.beanId, 'old-bean');
      expect(bag.sizeG, 250);
      expect(bag.roastDate!.millisecondsSinceEpoch, 1795000000 * 1000);
      expect(bag.createdAt.millisecondsSinceEpoch, 1796000000 * 1000);
      expect(bag.deletedAt, isNull);
    });

    test('the bag gets a proper random id', () async {
      final bag = await db.select(db.bags).getSingle();

      expect(bag.id, matches(_uuid));
      expect(bag.id, isNot('old-bean'));
    });

    test(
      'drops the roast date, size and stored remaining from beans',
      () async {
        await db.select(db.beans).get();

        expect(
          _columns(raw, 'beans'),
          unorderedEquals([
            'id',
            'name',
            'roaster',
            'origin',
            'roast_level',
            'created_at',
            'updated_at',
            'deleted_at',
          ]),
        );
      },
    );

    test('ends up with the version 8, 9 and 10 brews columns', () async {
      await db.select(db.brews).get();

      expect(
        _columns(raw, 'brews'),
        containsAll([
          ..._v8Columns,
          ..._v9Columns,
          ..._v10Columns,
          ..._v11Columns,
          ..._v12Columns,
          ..._v13Columns,
        ]),
      );
      expect(_nullable(raw, 'brews', 'yield_g'), isTrue);
    });

    test('existing shots read back as espresso', () async {
      final shots = await DriftBrewRepository(db).getAll();

      expect(shots, isNotEmpty);
      expect(shots.map((s) => s.method).toSet(), {BrewMethod.espresso});
    });

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });
  });

  group('upgrading from version 3', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      raw = sqlite3.openInMemory()
        ..execute(_v1BrewsTable)
        ..execute('ALTER TABLE brews ADD COLUMN bean_id TEXT NULL')
        ..execute(_v2BeansTable);
      for (final shot in [
        ('shot-a', 'bean-a'),
        ('shot-a2', 'bean-a'),
        ('shot-deleted-bean', 'bean-deleted'),
        ('shot-orphan', 'bean-gone'),
      ]) {
        raw.execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, bean_id, created_at, "
          "updated_at) VALUES ('${shot.$1}', 1796000000, 18.0, 36.0, '${shot.$2}', "
          "1796000000, 1796000000)",
        );
      }
      raw
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, created_at, updated_at) "
          "VALUES ('shot-no-bean', 1796000000, 18.0, 36.0, 1796000000, 1796000000)",
        )
        ..execute(
          "INSERT INTO beans (id, name, roast_date, amount_g, remaining_g, "
          "created_at, updated_at) VALUES ('bean-a', 'Guji', 1795000000, 250.0, "
          "250.0, 1796000000, 1796000000)",
        )
        ..execute(
          "INSERT INTO beans (id, name, amount_g, created_at, updated_at, "
          "deleted_at) VALUES ('bean-deleted', 'Old Bean', 340.0, 1796000000, "
          "1796000500, 1796000500)",
        )
        ..execute('PRAGMA user_version = 3');
      db = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
    });
    tearDown(() async {
      await db.close();
      raw.close();
    });

    Future<Map<String, List<BagShare>>> sharesOfEachShot() async => {
      for (final row in await db.select(db.brews).get()) row.id: row.bagShares,
    };

    test('every bean gets exactly one bag, deleted ones included', () async {
      final bags = await db.select(db.bags).get();

      expect(
        bags.map((b) => b.beanId),
        unorderedEquals(['bean-a', 'bean-deleted']),
      );
    });

    test('a bag carries its bean\'s roast date, size and deletion', () async {
      final bags = {
        for (final b in await db.select(db.bags).get()) b.beanId: b,
      };

      expect(bags['bean-a']!.sizeG, 250);
      expect(
        bags['bean-a']!.roastDate!.millisecondsSinceEpoch,
        1795000000 * 1000,
      );
      expect(bags['bean-a']!.deletedAt, isNull);
      expect(bags['bean-deleted']!.sizeG, 340);
      expect(bags['bean-deleted']!.roastDate, isNull);
      expect(
        bags['bean-deleted']!.deletedAt!.millisecondsSinceEpoch,
        1796000500 * 1000,
      );
    });

    test('every bag gets its own proper id', () async {
      final ids = (await db.select(db.bags).get()).map((b) => b.id).toList();

      expect(ids, everyElement(matches(_uuid)));
      expect(ids.toSet(), hasLength(ids.length));
    });

    test(
      'shots on a bean now take their whole dose from that bean\'s bag',
      () async {
        final bags = {
          for (final b in await db.select(db.bags).get()) b.beanId: b.id,
        };
        final shots = await sharesOfEachShot();

        expect(shots['shot-a'], [BagShare(bagId: bags['bean-a']!, grams: 18)]);
        expect(shots['shot-a2'], [BagShare(bagId: bags['bean-a']!, grams: 18)]);
        expect(shots['shot-deleted-bean'], [
          BagShare(bagId: bags['bean-deleted']!, grams: 18),
        ]);
      },
    );

    test(
      'a shot whose bean no longer exists, or that has none, has no shares',
      () async {
        final shots = await sharesOfEachShot();

        expect(shots['shot-orphan'], isEmpty);
        expect(shots['shot-no-bean'], isEmpty);
      },
    );

    test('shots keep their bean link', () async {
      final beans = {
        for (final r in await db.select(db.brews).get()) r.id: r.beanId,
      };

      expect(beans['shot-a'], 'bean-a');
      expect(beans['shot-orphan'], 'bean-gone');
      expect(beans['shot-no-bean'], isNull);
    });

    test(
      'keeps both beans, with the deletion time of the deleted one',
      () async {
        final beans = {
          for (final b in await db.select(db.beans).get()) b.id: b,
        };

        expect(beans['bean-a']!.name, 'Guji');
        expect(beans['bean-deleted']!.name, 'Old Bean');
        expect(
          beans['bean-deleted']!.deletedAt!.millisecondsSinceEpoch,
          1796000500 * 1000,
        );
      },
    );

    test(
      'the new beans table has no roast date, size or stored remaining',
      () async {
        await db.select(db.beans).get();

        expect(_columns(raw, 'beans'), isNot(contains('roast_date')));
        expect(_columns(raw, 'beans'), isNot(contains('amount_g')));
        expect(_columns(raw, 'beans'), isNot(contains('remaining_g')));
      },
    );

    test('ends up with the version 8, 9 and 10 brews columns', () async {
      await db.select(db.brews).get();

      expect(
        _columns(raw, 'brews'),
        containsAll([
          ..._v8Columns,
          ..._v9Columns,
          ..._v10Columns,
          ..._v11Columns,
          ..._v12Columns,
          ..._v13Columns,
        ]),
      );
      expect(_nullable(raw, 'brews', 'yield_g'), isTrue);
    });

    test('existing shots read back as espresso', () async {
      final shots = await DriftBrewRepository(db).getAll();

      expect(shots, isNotEmpty);
      expect(shots.map((s) => s.method).toSet(), {BrewMethod.espresso});
    });

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });

    test('can be opened again without redoing the upgrade', () async {
      final firstBags = (await db.select(db.bags).get())
          .map((b) => b.id)
          .toSet();
      await db.close();

      final again = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      addTearDown(again.close);

      expect(
        (await again.select(again.bags).get()).map((b) => b.id).toSet(),
        firstBags,
      );
    });
  });

  group('upgrading from version 4', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      raw = sqlite3.openInMemory()
        ..execute(_v1BrewsTable)
        ..execute('ALTER TABLE brews ADD COLUMN bean_id TEXT NULL')
        ..execute('ALTER TABLE brews ADD COLUMN bag_id TEXT NULL')
        ..execute(_v4BeansTable)
        ..execute(_v4BagsTable)
        ..execute(
          "INSERT INTO beans (id, name, created_at, updated_at) "
          "VALUES ('bean-a', 'Guji', 1796000000, 1796000000)",
        )
        ..execute(
          "INSERT INTO bags (id, bean_id, size_g, created_at, updated_at) "
          "VALUES ('bag-1', 'bean-a', 250.0, 1796000000, 1796000000)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, rating, notes, "
          "bean_id, bag_id, created_at, updated_at) VALUES "
          "('shot-1', 1796000100, 18.0, 36.0, 8.5, 'Great crema', 'bean-a', 'bag-1', 1796000100, 1796000100), "
          "('shot-2', 1796000200, 17.5, 36.0, NULL, NULL, 'bean-a', 'bag-1', 1796000200, 1796000200), "
          "('shot-no-bag', 1796000300, 18.0, 36.0, NULL, NULL, 'bean-a', NULL, 1796000300, 1796000300), "
          "('shot-no-bean', 1796000400, 18.0, 36.0, NULL, NULL, NULL, NULL, 1796000400, 1796000400)",
        )
        ..execute('PRAGMA user_version = 4');
      db = AppDatabase(NativeDatabase.opened(raw));
    });
    tearDown(() => db.close());

    Future<Map<String, List<BagShare>>> shares() async => {
      for (final row in await db.select(db.brews).get()) row.id: row.bagShares,
    };

    test('a shot on a bag takes its whole dose from that bag', () async {
      final s = await shares();

      expect(s['shot-1'], const [BagShare(bagId: 'bag-1', grams: 18)]);
      expect(s['shot-2'], const [BagShare(bagId: 'bag-1', grams: 17.5)]);
    });

    test('a shot with no bag, or no bean, has no shares', () async {
      final s = await shares();

      expect(s['shot-no-bag'], isEmpty);
      expect(s['shot-no-bean'], isEmpty);
    });

    test('the amount used from the bag is unchanged: 35.5 g', () async {
      final shots = await DriftBrewRepository(db).watchAll().first;
      final used = shots
          .expand((b) => b.bagShares)
          .where((s) => s.bagId == 'bag-1')
          .fold<double>(0, (sum, s) => sum + s.grams);

      expect(used, 35.5);
    });

    test('keeps every other value of every shot', () async {
      final shot = (await db.select(db.brews).get()).firstWhere(
        (r) => r.id == 'shot-1',
      );

      expect(shot.doseG, 18);
      expect(shot.yieldG, 36);
      expect(shot.rating, 8.5);
      expect(shot.notes, 'Great crema');
      expect(shot.beanId, 'bean-a');
      expect(await db.select(db.brews).get(), hasLength(4));
    });

    test(
      'drops the old single-bag column and adds the shares column',
      () async {
        await db.select(db.brews).get();

        expect(_columns(raw, 'brews'), isNot(contains('bag_id')));
        expect(_columns(raw, 'brews'), contains('bag_shares'));
      },
    );

    test('keeps the bean and bag untouched', () async {
      expect((await db.select(db.beans).getSingle()).name, 'Guji');
      final bag = await db.select(db.bags).getSingle();
      expect(bag.id, 'bag-1');
      expect(bag.sizeG, 250);
    });

    test('ends up with the version 8, 9 and 10 brews columns', () async {
      await db.select(db.brews).get();

      expect(
        _columns(raw, 'brews'),
        containsAll([
          ..._v8Columns,
          ..._v9Columns,
          ..._v10Columns,
          ..._v11Columns,
          ..._v12Columns,
          ..._v13Columns,
        ]),
      );
      expect(_nullable(raw, 'brews', 'yield_g'), isTrue);
    });

    test('existing shots read back as espresso', () async {
      final shots = await DriftBrewRepository(db).getAll();

      expect(shots, isNotEmpty);
      expect(shots.map((s) => s.method).toSet(), {BrewMethod.espresso});
    });

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });

    test('new shots can be saved with several shares', () async {
      await DriftBrewRepository(db).add(
        Brew(
          id: 'split',
          brewedAt: DateTime(2026, 12, 1, 8),
          doseG: 18,
          details: EspressoDetails(yieldG: 36),
          bagShares: const [
            BagShare(bagId: 'bag-1', grams: 10),
            BagShare(bagId: 'bag-2', grams: 8),
          ],
        ),
      );

      final saved = (await db.select(db.brews).get()).firstWhere(
        (r) => r.id == 'split',
      );
      expect(saved.bagShares, const [
        BagShare(bagId: 'bag-1', grams: 10),
        BagShare(bagId: 'bag-2', grams: 8),
      ]);
    });
  });

  group('upgrading from version 5', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      raw = sqlite3.openInMemory()
        ..execute(_v5BrewsTable)
        ..execute(_v4BeansTable)
        ..execute(_v4BagsTable)
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, rating, notes, "
          "bean_id, bag_shares, created_at, updated_at) VALUES "
          "('shot-1', 1796000100, 18.0, 36.0, 8.5, 'Great crema', 'bean-a', "
          "'[{\"bagId\":\"bag-1\",\"grams\":18.0}]', 1796000100, 1796000100), "
          "('shot-2', 1796000200, 18.0, 36.0, NULL, NULL, NULL, '[]', 1796000200, 1796000200)",
        )
        ..execute('PRAGMA user_version = 5');
      db = AppDatabase(NativeDatabase.opened(raw));
    });
    tearDown(() => db.close());

    test('existing shots are not a repeat of anything', () async {
      final shots = await DriftBrewRepository(db).getAll();

      expect(shots, hasLength(2));
      expect(shots.map((s) => s.basedOnBrewId), everyElement(isNull));
    });

    test('keeps every other value of every shot', () async {
      final shot = (await DriftBrewRepository(
        db,
      ).getAll()).firstWhere((s) => s.id == 'shot-1');

      expect(shot.doseG, 18);
      expect(shot.rating, 8.5);
      expect(shot.notes, 'Great crema');
      expect(shot.beanId, 'bean-a');
      expect(shot.bagShares, const [BagShare(bagId: 'bag-1', grams: 18)]);
    });

    test('adds the column', () async {
      await db.select(db.brews).get();

      expect(_columns(raw, 'brews'), contains('based_on_brew_id'));
      expect(_columns(raw, 'brews'), contains('flavors'));
    });

    test('a new shot can be saved as a repeat', () async {
      final repo = DriftBrewRepository(db);

      await repo.add(
        Brew(
          id: 'repeat',
          brewedAt: DateTime(2026, 12, 2, 8),
          doseG: 18,
          details: EspressoDetails(yieldG: 36),
          basedOnBrewId: 'shot-1',
        ),
      );

      final saved = (await repo.getAll()).firstWhere((s) => s.id == 'repeat');
      expect(saved.basedOnBrewId, 'shot-1');
    });

    test('ends up with the version 8, 9 and 10 brews columns', () async {
      await db.select(db.brews).get();

      expect(
        _columns(raw, 'brews'),
        containsAll([
          ..._v8Columns,
          ..._v9Columns,
          ..._v10Columns,
          ..._v11Columns,
          ..._v12Columns,
          ..._v13Columns,
        ]),
      );
      expect(_nullable(raw, 'brews', 'yield_g'), isTrue);
    });

    test('existing shots read back as espresso', () async {
      final shots = await DriftBrewRepository(db).getAll();

      expect(shots, isNotEmpty);
      expect(shots.map((s) => s.method).toSet(), {BrewMethod.espresso});
    });

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });
  });

  group('upgrading from version 6', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      expect(_v6BrewsTable, contains('based_on_brew_id'));
      raw = sqlite3.openInMemory()
        ..execute(_v6BrewsTable)
        ..execute(_v4BeansTable)
        ..execute(_v4BagsTable)
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, rating, taste, "
          "notes, bean_id, bag_shares, based_on_brew_id, created_at, updated_at) "
          "VALUES ('shot-1', 1796000100, 18.0, 36.0, 8.5, 'sour', 'Bright', "
          "'bean-a', '[]', 'shot-0', 1796000100, 1796000100)",
        )
        ..execute('PRAGMA user_version = 6');
      db = AppDatabase(NativeDatabase.opened(raw));
    });
    tearDown(() => db.close());

    test('existing shots have no flavors', () async {
      final shots = await DriftBrewRepository(db).getAll();

      expect(shots.single.flavors, isEmpty);
    });

    test('keeps every other value, including the repeat link', () async {
      final shot = (await DriftBrewRepository(db).getAll()).single;

      expect(shot.doseG, 18);
      expect(shot.rating, 8.5);
      expect(shot.notes, 'Bright');
      expect(shot.beanId, 'bean-a');
      expect(shot.basedOnBrewId, 'shot-0');
    });

    test('adds the column', () async {
      await db.select(db.brews).get();

      expect(_columns(raw, 'brews'), contains('flavors'));
    });

    test('a new shot can be saved with flavors', () async {
      final repo = DriftBrewRepository(db);

      await repo.add(
        Brew(
          id: 'new',
          brewedAt: DateTime(2026, 12, 2, 8),
          doseG: 18,
          details: EspressoDetails(yieldG: 36),
          flavors: const [FlavorTag.citrus],
        ),
      );

      final saved = (await repo.getAll()).firstWhere((s) => s.id == 'new');
      expect(saved.flavors, [FlavorTag.citrus]);
    });

    test('ends up with the version 8, 9 and 10 brews columns', () async {
      await db.select(db.brews).get();

      expect(
        _columns(raw, 'brews'),
        containsAll([
          ..._v8Columns,
          ..._v9Columns,
          ..._v10Columns,
          ..._v11Columns,
          ..._v12Columns,
          ..._v13Columns,
        ]),
      );
      expect(_nullable(raw, 'brews', 'yield_g'), isTrue);
    });

    test('existing shots read back as espresso', () async {
      final shots = await DriftBrewRepository(db).getAll();

      expect(shots, isNotEmpty);
      expect(shots.map((s) => s.method).toSet(), {BrewMethod.espresso});
    });

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });
  });

  group('upgrading from version 7', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      expect(_v7BrewsTable, contains('"flavors"'));
      raw = sqlite3.openInMemory()
        ..execute(_v7BrewsTable)
        ..execute(_v4BeansTable)
        ..execute(_v4BagsTable)
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, shot_time_s, "
          "grind_setting, water_temp_c, pressure_bar, preinfusion_s, rating, "
          "taste, notes, bean_id, bag_shares, based_on_brew_id, flavors, "
          "created_at, updated_at, deleted_at) "
          "VALUES ('shot-1', 1796000100, 18.0, 36.0, 28, '12', 93.0, 9.0, 6, "
          "8.5, 'balanced', 'Sweet', 'bean-a', "
          "'[{\"bagId\":\"bag-a\",\"grams\":18.0}]', 'shot-0', '[\"citrus\"]', "
          "1796000100, 1796000200, NULL)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, created_at, "
          "updated_at, deleted_at) VALUES ('gone', 1796000000, 18.0, 36.0, "
          "1796000000, 1796000000, 1796000300)",
        )
        ..execute('PRAGMA user_version = 7');
      db = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
    });
    tearDown(() async {
      await db.close();
      raw.close();
    });

    test('existing shots become espresso, every value kept', () async {
      final shot = (await DriftBrewRepository(db).getAll()).single;

      expect(shot.method, BrewMethod.espresso);
      expect(
        shot.details,
        const EspressoDetails(
          yieldG: 36,
          shotTimeS: 28,
          pressureBar: 9,
          preinfusionS: 6,
        ),
      );
      expect(shot.doseG, 18);
      expect(shot.grindSetting, '12');
      expect(shot.waterTempC, 93);
      expect(shot.rating, 8.5);
      expect(shot.notes, 'Sweet');
      expect(shot.beanId, 'bean-a');
      expect(shot.bagShares, const [BagShare(bagId: 'bag-a', grams: 18)]);
      expect(shot.basedOnBrewId, 'shot-0');
      expect(shot.flavors, [FlavorTag.citrus]);
    });

    test('a deleted shot stays deleted', () async {
      final rows = await db.select(db.brews).get();

      expect(rows, hasLength(2));
      expect(rows.firstWhere((r) => r.id == 'gone').deletedAt, isNotNull);
    });

    test('keeps the timestamps', () async {
      final row = (await db.select(db.brews).get()).firstWhere(
        (r) => r.id == 'shot-1',
      );

      expect(row.createdAt, DateTime.fromMillisecondsSinceEpoch(1796000100000));
      expect(row.updatedAt, DateTime.fromMillisecondsSinceEpoch(1796000200000));
    });

    test('adds the method and pour-over columns, empty', () async {
      await db.select(db.brews).get();

      expect(
        _columns(raw, 'brews'),
        containsAll([
          ..._v8Columns,
          ..._v9Columns,
          ..._v10Columns,
          ..._v11Columns,
          ..._v12Columns,
          ..._v13Columns,
        ]),
      );
      final row = raw.select("SELECT * FROM brews WHERE id = 'shot-1'").single;
      expect(row['method'], 'espresso');
      for (final c in _v8Columns.skip(1)) {
        expect(row[c], isNull, reason: c);
      }
    });

    test('yield becomes optional', () async {
      await db.select(db.brews).get();

      expect(_nullable(raw, 'brews', 'yield_g'), isTrue);
    });

    test('an espresso without a yield is refused by the table', () async {
      await db.select(db.brews).get();

      expect(
        () => raw.execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, created_at, "
          "updated_at) VALUES ('bad', 1, 18.0, 'espresso', 1, 1)",
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('a new pour-over can be saved next to the old shots', () async {
      final repo = DriftBrewRepository(db);
      final pourOver = Brew(
        id: 'po',
        brewedAt: DateTime(2026, 12, 2, 8),
        doseG: 15,
        details: const PourOverDetails(waterG: 250, pours: 3),
      );

      await repo.add(pourOver);

      final all = await repo.getAll();
      expect(all.map((b) => b.method).toSet(), {
        BrewMethod.espresso,
        BrewMethod.pourOver,
      });
      expect(all.firstWhere((b) => b.id == 'po'), pourOver);
    });

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });

    test('can be opened again without redoing the upgrade', () async {
      await db.select(db.brews).get();
      await db.close();

      // Adding the columns a second time would throw.
      final again = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      addTearDown(again.close);

      expect(await DriftBrewRepository(again).getAll(), hasLength(1));
      expect(_version(raw), _latest);
    });
  });

  group('upgrading a version 7 table built by earlier upgrades', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      raw = sqlite3.openInMemory()
        ..execute(_v7UpgradedBrewsTable)
        ..execute(_v4BeansTable)
        ..execute(_v4BagsTable)
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, yield_g, shot_time_s, "
          "rating, taste, bean_id, bag_shares, based_on_brew_id, flavors, "
          "created_at, updated_at) VALUES ('shot-1', 1796000100, 18.0, 36.0, "
          "21, 5.0, 'sour', 'bean-a', '[]', 'shot-0', '[\"chocolate\"]', "
          "1796000100, 1796000100)",
        )
        ..execute('PRAGMA user_version = 7');
      db = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
    });
    tearDown(() async {
      await db.close();
      raw.close();
    });

    test('keeps every value, whatever the column order', () async {
      final shot = (await DriftBrewRepository(db).getAll()).single;

      expect(shot.method, BrewMethod.espresso);
      expect(shot.details, const EspressoDetails(yieldG: 36, shotTimeS: 21));
      expect(shot.doseG, 18);
      expect(shot.rating, 5);
      expect(shot.beanId, 'bean-a');
      expect(shot.basedOnBrewId, 'shot-0');
      expect(shot.flavors, [FlavorTag.chocolate]);
    });

    test('ends up at the latest version with the new columns', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
      expect(
        _columns(raw, 'brews'),
        containsAll([
          ..._v8Columns,
          ..._v9Columns,
          ..._v10Columns,
          ..._v11Columns,
          ..._v12Columns,
          ..._v13Columns,
        ]),
      );
      expect(await db.select(db.teas).get(), isEmpty);
      expect(_nullable(raw, 'brews', 'yield_g'), isTrue);
    });
  });

  group('upgrading from version 8', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      raw = sqlite3.openInMemory()
        ..execute(_v8BrewsTable)
        ..execute(_v4BeansTable)
        ..execute(_v4BagsTable)
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, yield_g, "
          "shot_time_s, grind_setting, water_temp_c, pressure_bar, "
          "preinfusion_s, rating, taste, notes, bean_id, bag_shares, "
          "based_on_brew_id, flavors, created_at, updated_at) "
          "VALUES ('shot', 1796000100, 18.0, 'espresso', 36.0, 28, '12', 93.0, "
          "9.0, 6, 8.5, 'balanced', 'Sweet', 'bean-a', "
          "'[{\"bagId\":\"bag-a\",\"grams\":18.0}]', 'shot-0', '[\"citrus\"]', "
          "1796000100, 1796000200)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, water_g, "
          "bloom_water_g, bloom_s, pours, total_time_s, grind_setting, "
          "rating, taste, flavors, created_at, updated_at) "
          "VALUES ('po', 1796000300, 15.0, 'pourOver', 250.0, 45.0, 40, 3, "
          "190, '22', 7.0, 'sour', '[\"berry\"]', 1796000300, 1796000300)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, yield_g, "
          "created_at, updated_at, deleted_at) VALUES ('gone', 1796000000, "
          "18.0, 'espresso', 36.0, 1796000000, 1796000000, 1796000400)",
        )
        ..execute('PRAGMA user_version = 8');
      db = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
    });
    tearDown(() async {
      await db.close();
      raw.close();
    });

    test('every espresso value is kept', () async {
      final shot = (await DriftBrewRepository(
        db,
      ).getAll()).firstWhere((b) => b.id == 'shot');

      expect(
        shot.details,
        const EspressoDetails(
          yieldG: 36,
          shotTimeS: 28,
          pressureBar: 9,
          preinfusionS: 6,
        ),
      );
      expect(shot.doseG, 18);
      expect(shot.grindSetting, '12');
      expect(shot.waterTempC, 93);
      expect(shot.rating, 8.5);
      expect(shot.notes, 'Sweet');
      expect(shot.beanId, 'bean-a');
      expect(shot.bagShares, const [BagShare(bagId: 'bag-a', grams: 18)]);
      expect(shot.basedOnBrewId, 'shot-0');
      expect(shot.flavors, [FlavorTag.citrus]);
      expect(shot.teaId, isNull);
    });

    test('every pour-over value is kept', () async {
      final po = (await DriftBrewRepository(
        db,
      ).getAll()).firstWhere((b) => b.id == 'po');

      expect(
        po.details,
        const PourOverDetails(
          waterG: 250,
          bloomWaterG: 45,
          bloomS: 40,
          pours: 3,
          totalTimeS: 190,
        ),
      );
      expect(po.doseG, 15);
      expect(po.grindSetting, '22');
      expect(po.rating, 7);
      expect(po.flavors, [FlavorTag.berry]);
    });

    test('a deleted brew stays deleted, with its timestamps', () async {
      final rows = await db.select(db.brews).get();

      expect(rows, hasLength(3));
      final gone = rows.firstWhere((r) => r.id == 'gone');
      expect(
        gone.deletedAt,
        DateTime.fromMillisecondsSinceEpoch(1796000400000),
      );
      final shot = rows.firstWhere((r) => r.id == 'shot');
      expect(
        shot.updatedAt,
        DateTime.fromMillisecondsSinceEpoch(1796000200000),
      );
    });

    test('adds the tea columns, empty', () async {
      await db.select(db.brews).get();

      expect(_columns(raw, 'brews'), containsAll(_v9Columns));
      for (final id in ['shot', 'po']) {
        final row = raw.select('SELECT * FROM brews WHERE id = ?', [id]).single;
        expect(row['tea_id'], isNull, reason: id);
        expect(row['steep_s'], isNull, reason: id);
        expect(row['vessel'], isNull, reason: id);
        expect(row['additions'], '[]', reason: id);
      }
    });

    test('adds an empty teas table that works', () async {
      expect(await db.select(db.teas).get(), isEmpty);

      await db
          .into(db.teas)
          .insert(
            TeasCompanion.insert(
              id: 'tea-1',
              name: 'Da Hong Pao',
              type: const Value(TeaType.oolong),
              harvestYear: const Value(2025),
              createdAt: DateTime(2026, 12, 2),
              updatedAt: DateTime(2026, 12, 2),
            ),
          );

      final tea = await db.select(db.teas).getSingle();
      expect(tea.type, TeaType.oolong);
      expect(tea.harvestYear, 2025);
    });

    test('a new tea can be saved next to the coffee', () async {
      final repo = DriftBrewRepository(db);
      final tea = Brew(
        id: 'tea',
        brewedAt: DateTime(2026, 12, 2, 16),
        doseG: 2.5,
        details: const TeaDetails(waterG: 250, steepS: 180),
        teaId: 'tea-1',
      );

      await repo.add(tea);

      final all = await repo.getAll();
      expect(all.map((b) => b.method).toSet(), {
        BrewMethod.espresso,
        BrewMethod.pourOver,
        BrewMethod.tea,
      });
      expect(all.firstWhere((b) => b.id == 'tea'), tea);
    });

    test('the table refuses a tea without water', () async {
      await db.select(db.brews).get();

      expect(
        () => raw.execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, created_at, "
          "updated_at) VALUES ('bad', 1, 2.5, 'tea', 1, 1)",
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('still refuses an espresso without a yield', () async {
      await db.select(db.brews).get();

      expect(
        () => raw.execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, created_at, "
          "updated_at) VALUES ('bad', 1, 18.0, 'espresso', 1, 1)",
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });

    test('can be opened again without redoing the upgrade', () async {
      await db.select(db.brews).get();
      await db.close();

      // Adding the columns or the teas table a second time would throw.
      final again = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      addTearDown(again.close);

      expect(await DriftBrewRepository(again).getAll(), hasLength(2));
      expect(_version(raw), _latest);
    });
  });

  group('upgrading from version 9', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      raw = sqlite3.openInMemory()
        ..execute(_v9BrewsTable)
        ..execute(_v4BeansTable)
        ..execute(_v4BagsTable)
        ..execute(_v9TeasTable)
        ..execute(
          "INSERT INTO teas (id, name, type, vendor, origin, harvest_year, "
          "created_at, updated_at) VALUES ('tea-1', 'Da Hong Pao', 'oolong', "
          "'Yunnan Sourcing', 'Wuyi', 2024, 1796000000, 1796000000)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, yield_g, "
          "shot_time_s, grind_setting, water_temp_c, pressure_bar, "
          "preinfusion_s, rating, taste, notes, bean_id, bag_shares, "
          "based_on_brew_id, flavors, created_at, updated_at) VALUES "
          "('shot', 1796000000, 18.0, 'espresso', 36.0, 28, '12', 93.0, "
          "9.0, 6, 8.5, 'balanced', 'Sweet', 'bean-a', "
          "'[{\"bagId\":\"bag-a\",\"grams\":18.0}]', 'shot-0', "
          "'[\"citrus\"]', 1796000000, 1796000200)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, water_g, "
          "bloom_water_g, bloom_s, pours, total_time_s, grind_setting, rating, "
          "flavors, created_at, updated_at) VALUES ('po', 1796000100, 15.0, "
          "'pourOver', 250.0, 45.0, 40, 3, 190, '22', 7.0, '[\"berry\"]', "
          "1796000100, 1796000100)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, water_g, steep_s, "
          "vessel, additions, water_temp_c, taste, tea_id, flavors, "
          "created_at, updated_at) VALUES ('tea', 1796000300, 2.5, 'tea', "
          "250.0, 180, 'teapot', '[\"milk\",\"honey\"]', 95.0, 'strong', "
          "'tea-1', '[\"malty\"]', 1796000300, 1796000300)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, yield_g, "
          "created_at, updated_at, deleted_at) VALUES ('gone', 1796000000, "
          "18.0, 'espresso', 36.0, 1796000000, 1796000000, 1796000400)",
        )
        ..execute('PRAGMA user_version = 9');
      db = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
    });
    tearDown(() async {
      await db.close();
      raw.close();
    });

    Future<Brew> read(String id) async =>
        (await DriftBrewRepository(db).getAll()).firstWhere((b) => b.id == id);

    test('every espresso value is kept', () async {
      final shot = await read('shot');

      expect(
        shot.details,
        const EspressoDetails(
          yieldG: 36,
          shotTimeS: 28,
          pressureBar: 9,
          preinfusionS: 6,
        ),
      );
      expect(shot.doseG, 18);
      expect(shot.grindSetting, '12');
      expect(shot.waterTempC, 93);
      expect(shot.rating, 8.5);
      expect(shot.taste, Taste.balanced);
      expect(shot.notes, 'Sweet');
      expect(shot.beanId, 'bean-a');
      expect(shot.bagShares, const [BagShare(bagId: 'bag-a', grams: 18)]);
      expect(shot.basedOnBrewId, 'shot-0');
      expect(shot.flavors, [FlavorTag.citrus]);
    });

    test('every pour-over value is kept', () async {
      final po = await read('po');

      expect(
        po.details,
        const PourOverDetails(
          waterG: 250,
          bloomWaterG: 45,
          bloomS: 40,
          pours: 3,
          totalTimeS: 190,
        ),
      );
      expect(po.grindSetting, '22');
      expect(po.rating, 7);
      expect(po.flavors, [FlavorTag.berry]);
    });

    test('every tea value is kept', () async {
      final tea = await read('tea');

      expect(
        tea.details,
        const TeaDetails(
          waterG: 250,
          steepS: 180,
          vessel: Vessel.teapot,
          additions: [TeaAddition.milk, TeaAddition.honey],
        ),
      );
      expect(tea.doseG, 2.5);
      expect(tea.waterTempC, 95);
      expect(tea.taste, Taste.strong);
      expect(tea.teaId, 'tea-1');
      expect(tea.flavors, [FlavorTag.malty]);
    });

    test('a deleted brew stays deleted, with its timestamps', () async {
      final rows = await db.select(db.brews).get();

      expect(rows, hasLength(4));
      final gone = rows.firstWhere((r) => r.id == 'gone');
      expect(
        gone.deletedAt,
        DateTime.fromMillisecondsSinceEpoch(1796000400000),
      );
      expect(
        rows.firstWhere((r) => r.id == 'shot').updatedAt,
        DateTime.fromMillisecondsSinceEpoch(1796000200000),
      );
    });

    test('keeps the tea untouched', () async {
      final tea = await db.select(db.teas).getSingle();

      expect(tea.name, 'Da Hong Pao');
      expect(tea.type, TeaType.oolong);
      expect(tea.vendor, 'Yunnan Sourcing');
      expect(tea.harvestYear, 2024);
    });

    test('adds the gongfu columns, empty', () async {
      await db.select(db.brews).get();

      expect(_columns(raw, 'brews'), containsAll(_v10Columns));
      for (final id in ['shot', 'po', 'tea']) {
        final row = raw.select('SELECT * FROM brews WHERE id = ?', [id]).single;
        expect(row['rinse'], isNull, reason: id);
        expect(row['steeps'], '[]', reason: id);
        expect(row['machine'], isNull, reason: id);
      }
    });

    test('a new gongfu session can be saved next to the rest', () async {
      final repo = DriftBrewRepository(db);
      final session = Brew(
        id: 'g',
        brewedAt: DateTime(2026, 12, 3, 15),
        doseG: 5,
        details: const GongfuDetails(
          vesselMl: 100,
          rinse: true,
          steeps: [
            Steep(seconds: 10),
            Steep(seconds: 15, note: 'sweet'),
          ],
        ),
        teaId: 'tea-1',
      );

      await repo.add(session);

      // Drip, French press and AeroPress are newer than this.
      final all = await repo.getAll();
      expect(
        all.map((b) => b.method).toSet(),
        BrewMethod.values.toSet().difference({
          BrewMethod.drip,
          BrewMethod.frenchPress,
          BrewMethod.aeroPress,
          BrewMethod.coldBrew,
        }),
      );
      expect(all.firstWhere((b) => b.id == 'g'), session);
    });

    test('ends with the same brews table as a fresh install', () async {
      await db.select(db.brews).get();
      final freshRaw = sqlite3.openInMemory();
      final fresh = AppDatabase(
        NativeDatabase.opened(freshRaw, closeUnderlyingOnClose: false),
      );
      await fresh.select(fresh.brews).get();
      addTearDown(() async {
        await fresh.close();
        freshRaw.close();
      });

      String brewsSql(Database d) =>
          d
                  .select("SELECT sql FROM sqlite_master WHERE name = 'brews'")
                  .single['sql']
              as String;
      expect(brewsSql(raw), brewsSql(freshRaw));
      expect(
        brewsSql(raw),
        contains("method = 'gongfu' AND water_g IS NOT NULL"),
      );
    });

    test('the table refuses a gongfu session without a vessel size', () async {
      await db.select(db.brews).get();

      expect(
        () => raw.execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, created_at, "
          "updated_at) VALUES ('bad', 1, 5.0, 'gongfu', 1, 1)",
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test(
      'still refuses an espresso without a yield or a tea without water',
      () async {
        await db.select(db.brews).get();

        for (final method in ['espresso', 'tea', 'pourOver']) {
          expect(
            () => raw.execute(
              "INSERT INTO brews (id, brewed_at, dose_g, method, created_at, "
              "updated_at) VALUES ('bad', 1, 5.0, '$method', 1, 1)",
            ),
            throwsA(isA<SqliteException>()),
            reason: method,
          );
        }
      },
    );

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });

    test('can be opened again without redoing the upgrade', () async {
      await db.select(db.brews).get();
      await db.close();

      // Adding the gongfu columns a second time would throw.
      final again = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      addTearDown(again.close);

      expect(await DriftBrewRepository(again).getAll(), hasLength(3));
      expect(_version(raw), _latest);
    });
  });

  group('upgrading from version 10', () {
    late Database raw;
    late AppDatabase db;

    setUp(() {
      raw = sqlite3.openInMemory()
        ..execute(_v10BrewsTable)
        ..execute(_v4BeansTable)
        ..execute(_v4BagsTable)
        ..execute(_v9TeasTable)
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, yield_g, "
          "shot_time_s, grind_setting, water_temp_c, pressure_bar, "
          "preinfusion_s, rating, taste, notes, bean_id, bag_shares, "
          "based_on_brew_id, flavors, created_at, updated_at) VALUES "
          "('shot', 1796000000, 18.0, 'espresso', 36.0, 28, '12', 93.0, "
          "9.0, 6, 8.5, 'balanced', 'Sweet', 'bean-a', "
          "'[{\"bagId\":\"bag-a\",\"grams\":18.0}]', 'shot-0', "
          "'[\"citrus\"]', 1796000000, 1796000200)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, water_g, "
          "bloom_water_g, bloom_s, pours, total_time_s, grind_setting, rating, "
          "flavors, created_at, updated_at) VALUES ('po', 1796000100, 15.0, "
          "'pourOver', 250.0, 45.0, 40, 3, 190, '22', 7.0, '[\"berry\"]', "
          "1796000100, 1796000100)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, water_g, steep_s, "
          "vessel, additions, water_temp_c, taste, tea_id, flavors, "
          "created_at, updated_at) VALUES ('tea', 1796000300, 2.5, 'tea', "
          "250.0, 180, 'teapot', '[\"milk\",\"honey\"]', 95.0, 'strong', "
          "'tea-1', '[\"malty\"]', 1796000300, 1796000300)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, water_g, rinse, "
          "steeps, tea_id, created_at, updated_at) VALUES ('g', 1796000500, "
          "5.0, 'gongfu', 100.0, 1, "
          "'[{\"s\":10},{\"s\":15,\"note\":\"sweet\"}]', 'tea-1', "
          "1796000500, 1796000500)",
        )
        ..execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, yield_g, "
          "created_at, updated_at, deleted_at) VALUES ('gone', 1796000000, "
          "18.0, 'espresso', 36.0, 1796000000, 1796000000, 1796000400)",
        )
        ..execute('PRAGMA user_version = 10');
      db = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
    });
    tearDown(() async {
      await db.close();
      raw.close();
    });

    Future<Brew> read(String id) async =>
        (await DriftBrewRepository(db).getAll()).firstWhere((b) => b.id == id);

    test('every espresso value is kept', () async {
      final shot = await read('shot');

      expect(
        shot.details,
        const EspressoDetails(
          yieldG: 36,
          shotTimeS: 28,
          pressureBar: 9,
          preinfusionS: 6,
        ),
      );
      expect(shot.grindSetting, '12');
      expect(shot.rating, 8.5);
      expect(shot.taste, Taste.balanced);
      expect(shot.notes, 'Sweet');
      expect(shot.bagShares, const [BagShare(bagId: 'bag-a', grams: 18)]);
      expect(shot.basedOnBrewId, 'shot-0');
      expect(shot.flavors, [FlavorTag.citrus]);
    });

    test('every pour-over value is kept, and it stays a pour-over', () async {
      final po = await read('po');

      expect(
        po.details,
        const PourOverDetails(
          waterG: 250,
          bloomWaterG: 45,
          bloomS: 40,
          pours: 3,
          totalTimeS: 190,
        ),
      );
      expect(po.drip, isNull);
    });

    test('every tea value is kept', () async {
      final tea = await read('tea');

      expect(
        tea.details,
        const TeaDetails(
          waterG: 250,
          steepS: 180,
          vessel: Vessel.teapot,
          additions: [TeaAddition.milk, TeaAddition.honey],
        ),
      );
      expect(tea.teaId, 'tea-1');
    });

    test('every gongfu value is kept', () async {
      final session = await read('g');

      expect(
        session.details,
        const GongfuDetails(
          vesselMl: 100,
          rinse: true,
          steeps: [
            Steep(seconds: 10),
            Steep(seconds: 15, note: 'sweet'),
          ],
        ),
      );
    });

    test('a deleted brew stays deleted, with its timestamps', () async {
      final rows = await db.select(db.brews).get();

      expect(rows, hasLength(5));
      expect(
        rows.firstWhere((r) => r.id == 'gone').deletedAt,
        DateTime.fromMillisecondsSinceEpoch(1796000400000),
      );
      expect(
        rows.firstWhere((r) => r.id == 'shot').updatedAt,
        DateTime.fromMillisecondsSinceEpoch(1796000200000),
      );
    });

    test('adds the machine column, empty', () async {
      await db.select(db.brews).get();

      expect(_columns(raw, 'brews'), containsAll(_v11Columns));
      expect(_columns(raw, 'brews'), containsAll(_v12Columns));
      expect(_columns(raw, 'brews'), containsAll(_v13Columns));
      for (final id in ['shot', 'po', 'tea', 'g', 'gone']) {
        final row = raw.select('SELECT * FROM brews WHERE id = ?', [id]).single;
        expect(row['machine'], isNull, reason: id);
      }
    });

    test('a new drip brew can be saved next to the rest', () async {
      final repo = DriftBrewRepository(db);
      final drip = Brew(
        id: 'd',
        brewedAt: DateTime(2026, 12, 4, 7),
        doseG: 30,
        details: const DripDetails(
          waterG: 500,
          brewTimeS: 330,
          machine: 'Moccamaster',
        ),
      );

      await repo.add(drip);

      final all = await repo.getAll();
      // French press, AeroPress and cold brew are newer than this.
      expect(
        all.map((b) => b.method).toSet(),
        BrewMethod.values.toSet().difference({
          BrewMethod.frenchPress,
          BrewMethod.aeroPress,
          BrewMethod.coldBrew,
        }),
      );
      expect(all.firstWhere((b) => b.id == 'd'), drip);
    });

    test('a new French press and AeroPress brew can be saved', () async {
      final repo = DriftBrewRepository(db);
      final press = Brew(
        id: 'f',
        brewedAt: DateTime(2026, 12, 5, 7),
        doseG: 30,
        details: const FrenchPressDetails(waterG: 500, steepS: 240),
      );
      final aero = Brew(
        id: 'a',
        brewedAt: DateTime(2026, 12, 5, 8),
        doseG: 15,
        details: const AeroPressDetails(
          waterG: 230,
          brewTimeS: 120,
          inverted: true,
        ),
      );

      await repo.add(press);
      await repo.add(aero);

      final all = await repo.getAll();
      // This old database has no drip brew.
      expect(
        all.map((b) => b.method).toSet(),
        BrewMethod.values.toSet().difference({
          BrewMethod.drip,
          BrewMethod.coldBrew,
        }),
      );
      expect(all.firstWhere((b) => b.id == 'f'), press);
      expect(all.firstWhere((b) => b.id == 'a'), aero);
    });

    test('a new cold brew can be saved', () async {
      final repo = DriftBrewRepository(db);
      final cold = Brew(
        id: 'c',
        brewedAt: DateTime(2026, 12, 6, 7),
        doseG: 100,
        details: const ColdBrewDetails(
          waterG: 800,
          steepS: 57600,
          concentrate: true,
          dilutionG: 400,
        ),
      );

      await repo.add(cold);

      final all = await repo.getAll();
      expect(all.firstWhere((b) => b.id == 'c'), cold);
    });

    test('ends with the same brews table as a fresh install', () async {
      await db.select(db.brews).get();
      final freshRaw = sqlite3.openInMemory();
      final fresh = AppDatabase(
        NativeDatabase.opened(freshRaw, closeUnderlyingOnClose: false),
      );
      await fresh.select(fresh.brews).get();
      addTearDown(() async {
        await fresh.close();
        freshRaw.close();
      });

      String brewsSql(Database d) =>
          d
                  .select("SELECT sql FROM sqlite_master WHERE name = 'brews'")
                  .single['sql']
              as String;
      expect(brewsSql(raw), brewsSql(freshRaw));
      expect(
        brewsSql(raw),
        contains("method = 'drip' AND water_g IS NOT NULL"),
      );
    });

    test('the table refuses a drip brew without water', () async {
      await db.select(db.brews).get();

      expect(
        () => raw.execute(
          "INSERT INTO brews (id, brewed_at, dose_g, method, created_at, "
          "updated_at) VALUES ('bad', 1, 30.0, 'drip', 1, 1)",
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('still refuses every other method without its main value', () async {
      await db.select(db.brews).get();

      for (final method in ['espresso', 'pourOver', 'tea', 'gongfu']) {
        expect(
          () => raw.execute(
            "INSERT INTO brews (id, brewed_at, dose_g, method, created_at, "
            "updated_at) VALUES ('bad', 1, 5.0, '$method', 1, 1)",
          ),
          throwsA(isA<SqliteException>()),
          reason: method,
        );
      }
    });

    test('moves the stored version to the latest', () async {
      await db.select(db.brews).get();

      expect(_version(raw), _latest);
    });

    test('can be opened again without redoing the upgrade', () async {
      await db.select(db.brews).get();
      await db.close();

      // Adding the machine column a second time would throw.
      final again = AppDatabase(
        NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
      );
      addTearDown(again.close);

      expect(await DriftBrewRepository(again).getAll(), hasLength(4));
      expect(_version(raw), _latest);
    });
  });
}
