import 'package:drift/drift.dart';

import 'bag_shares_converter.dart';
import 'flavor_tags_converter.dart';
import '../domain/taste.dart';

/// Espresso shots. Rows are never removed: deleting sets [deletedAt], so a
/// future sync can tell "deleted" from "never existed".
@DataClassName('BrewRow')
class Brews extends Table {
  TextColumn get id => text()();
  DateTimeColumn get brewedAt => dateTime()();
  RealColumn get doseG => real()();
  RealColumn get yieldG => real()();
  IntColumn get shotTimeS => integer().nullable()();
  TextColumn get grindSetting => text().nullable()();
  RealColumn get waterTempC => real().nullable()();
  RealColumn get pressureBar => real().nullable()();
  IntColumn get preinfusionS => integer().nullable()();
  RealColumn get rating => real().nullable()();
  TextColumn get taste => textEnum<Taste>().nullable()();
  TextColumn get notes => text().nullable()();

  /// Id of the bean used. Not a hard link: beans can be deleted, and a
  /// missing bean just shows no name.
  TextColumn get beanId => text().nullable()();

  /// Which bags the dose came out of, and how much from each (JSON).
  TextColumn get bagShares => text()
      .map(const BagSharesConverter())
      .withDefault(const Constant('[]'))();

  /// Id of the shot this one was repeated from, if any. Not a hard link: that
  /// shot can be deleted.
  TextColumn get basedOnBrewId => text().nullable()();

  /// What was tasted: flavor tag names (JSON).
  TextColumn get flavors => text()
      .map(const FlavorTagsConverter())
      .withDefault(const Constant('[]'))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
