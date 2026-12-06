import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/beans/data/bags_table.dart';
import '../../features/beans/data/beans_table.dart';
import '../../features/beans/domain/bean.dart';
import '../../features/brews/data/bag_shares_converter.dart';
import '../../features/brews/data/brews_table.dart';
import '../../features/brews/data/flavor_tags_converter.dart';
import '../../features/brews/data/steeps_converter.dart';
import '../../features/brews/data/tea_additions_converter.dart';
import '../../features/brews/domain/bag_share.dart';
import '../../features/brews/domain/brew_details.dart';
import '../../features/brews/domain/brew_method.dart';
import '../../features/brews/domain/flavor_tag.dart';
import '../../features/brews/domain/taste.dart';
import '../../features/teas/data/teas_table.dart';
import '../../features/teas/domain/tea.dart';

part 'app_database.g.dart';

/// A random UUID (version 4), made in SQL, for rows created by an upgrade.
const _sqlUuid =
    "lower(hex(randomblob(4))) || '-' || lower(hex(randomblob(2))) || '-4' || "
    "substr(lower(hex(randomblob(2))), 2) || '-' || "
    "substr('89ab', 1 + (abs(random()) % 4), 1) || "
    "substr(lower(hex(randomblob(2))), 2) || '-' || lower(hex(randomblob(6)))";

/// The app's local SQLite database.
@DriftDatabase(tables: [Brews, Beans, Bags, Teas])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file.
  factory AppDatabase.onDevice() =>
      AppDatabase(driftDatabase(name: 'brewshare'));

  /// Version 1: brews. 2: adds beans. 3: shots get a bean. 4: beans are split
  /// into beans and bags, and shots get a bag. 5: a shot can take its dose
  /// from several bags, so it records a share per bag instead of one bag. 6:
  /// a shot can be a repeat of an earlier one. 7: a shot can have flavor
  /// tags. 8: brews have a method (espresso or pour-over) with pour-over
  /// columns, and yield is only required for espresso. 9: teas, and brews
  /// can be tea (with a tea, steep time, vessel and additions). 10: brews can
  /// be gongfu sessions (with a rinse and a list of steeps). 11: brews can be
  /// drip machine brews (with a machine name). 12: brews can be French press
  /// or AeroPress (with an inverted flag). 13: brews can be cold brew (with a
  /// concentrate flag and a dilution).
  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(beans);
      if (from < 3) await m.addColumn(brews, brews.beanId);
      if (from < 4) {
        await m.createTable(bags);
        // Version 4 gave shots a single bag. That column is replaced in
        // version 5, so it is added by hand here and dropped below.
        await customStatement('ALTER TABLE brews ADD COLUMN bag_id TEXT NULL');
        // Beans from version 2 and 3 carry the roast date and size. Each
        // becomes a bean with one bag, and its shots point at that bag.
        if (from >= 2) {
          await customStatement('''
            INSERT INTO bags (id, bean_id, roast_date, size_g, created_at,
                              updated_at, deleted_at)
            SELECT $_sqlUuid, id, roast_date, amount_g, created_at,
                   updated_at, deleted_at
            FROM beans
          ''');
          await customStatement('''
            UPDATE brews
            SET bag_id = (SELECT g.id FROM bags g
                          WHERE g.bean_id = brews.bean_id LIMIT 1)
            WHERE bean_id IS NOT NULL
          ''');
          // Rebuild beans without the columns that moved to bags.
          await m.alterTable(TableMigration(beans));
        }
      }
      if (from < 5) {
        await m.addColumn(brews, brews.bagShares);
        // A shot on one bag becomes one share holding its whole dose.
        await customStatement('''
          UPDATE brews
          SET bag_shares = '[{"bagId":"' || bag_id || '","grams":' || dose_g || '}]'
          WHERE bag_id IS NOT NULL
        ''');
        // The old single-bag column goes in the rebuild below.
      }
      if (from < 6) await m.addColumn(brews, brews.basedOnBrewId);
      if (from < 7) await m.addColumn(brews, brews.flavors);
      if (from < 8) {
        // Every existing row is an espresso: the default says so.
        await m.addColumn(brews, brews.method);
        await m.addColumn(brews, brews.waterG);
        await m.addColumn(brews, brews.bloomWaterG);
        await m.addColumn(brews, brews.bloomS);
        await m.addColumn(brews, brews.pours);
        await m.addColumn(brews, brews.totalTimeS);
      }
      if (from < 9) {
        await m.createTable(teas);
        await m.addColumn(brews, brews.teaId);
        await m.addColumn(brews, brews.steepS);
        await m.addColumn(brews, brews.vessel);
        await m.addColumn(brews, brews.additions);
      }
      if (from < 10) {
        await m.addColumn(brews, brews.rinse);
        await m.addColumn(brews, brews.steeps);
      }
      if (from < 11) await m.addColumn(brews, brews.machine);
      if (from < 12) await m.addColumn(brews, brews.inverted);
      if (from < 13) {
        await m.addColumn(brews, brews.concentrate);
        await m.addColumn(brews, brews.dilutionG);
        // Rebuild brews from the current definition, once for every older
        // version: the method check gains drip, French press, AeroPress and
        // cold brew (gongfu before version 10, tea before version 9; a check
        // can't be changed in place), yield becomes
        // optional (before version 8), and the old single-bag column is
        // dropped (before version 5). Every column above has to exist before
        // this, since the rebuild copies all of them.
        await m.alterTable(TableMigration(brews));
      }
    },
  );
}
