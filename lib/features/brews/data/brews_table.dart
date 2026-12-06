import 'package:drift/drift.dart';

import 'bag_shares_converter.dart';
import 'flavor_tags_converter.dart';
import 'steeps_converter.dart';
import 'tea_additions_converter.dart';
import '../domain/brew_details.dart';
import '../domain/brew_method.dart';
import '../domain/taste.dart';

/// Brews of every method. Rows are never removed: deleting sets [deletedAt],
/// so a future sync can tell "deleted" from "never existed".
///
/// Shared values have their own columns; each method's own values sit in
/// nullable columns that only that method fills in.
@DataClassName('BrewRow')
class Brews extends Table {
  TextColumn get id => text()();
  DateTimeColumn get brewedAt => dateTime()();
  RealColumn get doseG => real()();

  /// How it was brewed. Rows from before methods existed are espresso.
  TextColumn get method =>
      textEnum<BrewMethod>().withDefault(Constant(BrewMethod.espresso.name))();

  // Espresso only. Yield is set on every espresso (see [customConstraints]).
  RealColumn get yieldG => real().nullable()();
  IntColumn get shotTimeS => integer().nullable()();
  TextColumn get grindSetting => text().nullable()();
  RealColumn get waterTempC => real().nullable()();
  RealColumn get pressureBar => real().nullable()();
  IntColumn get preinfusionS => integer().nullable()();

  // Pour-over only, except water, which every method but espresso uses too (for
  // gongfu it is the vessel size), and total time, which drip, French press,
  // AeroPress and cold brew use as their brew time. Water is set on every brew that is
  // not an espresso (see [customConstraints]).
  RealColumn get waterG => real().nullable()();
  RealColumn get bloomWaterG => real().nullable()();
  IntColumn get bloomS => integer().nullable()();
  IntColumn get pours => integer().nullable()();
  IntColumn get totalTimeS => integer().nullable()();

  // Tea only (plus water above).
  IntColumn get steepS => integer().nullable()();
  TextColumn get vessel => textEnum<Vessel>().nullable()();

  /// What went into the cup (JSON).
  TextColumn get additions => text()
      .map(const TeaAdditionsConverter())
      .withDefault(const Constant('[]'))();

  // Gongfu only (plus water above, holding the vessel size).

  /// Whether the leaf was rinsed first. Null for other methods.
  BoolColumn get rinse => boolean().nullable()();

  /// Every steep of the session, with its time and note (JSON).
  TextColumn get steeps =>
      text().map(const SteepsConverter()).withDefault(const Constant('[]'))();

  // AeroPress only (plus water and total time above, which French press uses
  // for its steep time too).

  /// Whether it was brewed upside down. Null for other methods.
  BoolColumn get inverted => boolean().nullable()();

  // Cold brew only (plus water, and total time above for its steep time).

  /// Whether it was made as a concentrate. Null for other methods.
  BoolColumn get concentrate => boolean().nullable()();

  /// Water or milk added to dilute a concentrate, in grams.
  RealColumn get dilutionG => real().nullable()();

  // Drip only (plus water and total time above).

  /// Which machine made it, like "Moccamaster". Null when none was given.
  TextColumn get machine => text().nullable()();

  RealColumn get rating => real().nullable()();
  TextColumn get taste => textEnum<Taste>().nullable()();
  TextColumn get notes => text().nullable()();

  /// Id of the bean used. Not a hard link: beans can be deleted, and a
  /// missing bean just shows no name.
  TextColumn get beanId => text().nullable()();

  /// Id of the tea used. Not a hard link, like [beanId].
  TextColumn get teaId => text().nullable()();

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

  /// Each method's main value must be there, so a half-written brew can't be
  /// stored.
  @override
  List<String> get customConstraints => const [
    "CHECK ((method = 'espresso' AND yield_g IS NOT NULL) OR "
        "(method = 'pourOver' AND water_g IS NOT NULL) OR "
        "(method = 'tea' AND water_g IS NOT NULL) OR "
        "(method = 'gongfu' AND water_g IS NOT NULL) OR "
        "(method = 'drip' AND water_g IS NOT NULL) OR "
        "(method = 'frenchPress' AND water_g IS NOT NULL) OR "
        "(method = 'aeroPress' AND water_g IS NOT NULL) OR "
        "(method = 'coldBrew' AND water_g IS NOT NULL))",
  ];
}
