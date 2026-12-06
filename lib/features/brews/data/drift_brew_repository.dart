import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/brew.dart';
import '../domain/brew_details.dart';
import '../domain/brew_method.dart';
import '../domain/brew_repository.dart';

/// [BrewRepository] backed by the local drift database.
class DriftBrewRepository implements BrewRepository {
  DriftBrewRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Future<void> add(Brew brew) async {
    final now = _now();
    await _db
        .into(_db.brews)
        .insert(
          _toColumns(brew).copyWith(
            id: Value(brew.id),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Future<List<Brew>> getAll() async {
    final query = _db.select(_db.brews)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.brewedAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return (await query.get()).map(_toDomain).toList();
  }

  @override
  Stream<List<Brew>> watchAll() {
    final query = _db.select(_db.brews)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.brewedAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Brew?> watchById(String id) {
    final query = _db.select(_db.brews)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<void> update(Brew brew) async {
    final changed =
        await (_db.update(_db.brews)
              ..where((t) => t.id.equals(brew.id) & t.deletedAt.isNull()))
            .write(_toColumns(brew).copyWith(updatedAt: Value(_now())));
    if (changed == 0) {
      throw StateError('No brew with id ${brew.id} to update');
    }
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(
      _db.brews,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNotNull())).write(
      BrewsCompanion(deletedAt: const Value(null), updatedAt: Value(_now())),
    );
  }

  @override
  Future<void> delete(String id) async {
    final now = _now();
    await (_db.update(_db.brews)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .write(BrewsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  }

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) {
    return (_db.delete(_db.brews)..where(
          (t) =>
              t.deletedAt.isNotNull() & t.deletedAt.isSmallerThanValue(cutoff),
        ))
        .go();
  }

  /// Every stored value of [brew] except its id and timestamps.
  ///
  /// Each column is written, nulls included, so an edit that clears a field
  /// clears it, and a brew that changes method loses the old method's values.
  BrewsCompanion _toColumns(Brew brew) {
    final espresso = brew.espresso;
    final pourOver = brew.pourOver;
    final tea = brew.tea;
    final gongfu = brew.gongfu;
    final drip = brew.drip;
    final frenchPress = brew.frenchPress;
    final aeroPress = brew.aeroPress;
    final coldBrew = brew.coldBrew;
    return BrewsCompanion(
      brewedAt: Value(brew.brewedAt),
      doseG: Value(brew.doseG),
      method: Value(brew.method),
      yieldG: Value(espresso?.yieldG),
      shotTimeS: Value(espresso?.shotTimeS),
      pressureBar: Value(espresso?.pressureBar),
      preinfusionS: Value(espresso?.preinfusionS),
      waterG: Value(
        pourOver?.waterG ??
            tea?.waterG ??
            gongfu?.vesselMl ??
            drip?.waterG ??
            frenchPress?.waterG ??
            aeroPress?.waterG ??
            coldBrew?.waterG,
      ),
      bloomWaterG: Value(pourOver?.bloomWaterG),
      bloomS: Value(pourOver?.bloomS),
      pours: Value(pourOver?.pours),
      totalTimeS: Value(
        pourOver?.totalTimeS ??
            drip?.brewTimeS ??
            frenchPress?.steepS ??
            aeroPress?.brewTimeS ??
            coldBrew?.steepS,
      ),
      steepS: Value(tea?.steepS),
      vessel: Value(tea?.vessel),
      additions: Value(tea?.additions ?? const []),
      rinse: Value(gongfu?.rinse),
      steeps: Value(gongfu?.steeps ?? const []),
      machine: Value(drip?.machine),
      inverted: Value(aeroPress?.inverted),
      concentrate: Value(coldBrew?.concentrate),
      dilutionG: Value(coldBrew?.dilutionG),
      grindSetting: Value(brew.grindSetting),
      waterTempC: Value(brew.waterTempC),
      rating: Value(brew.rating),
      taste: Value(brew.taste),
      notes: Value(brew.notes),
      beanId: Value(brew.beanId),
      teaId: Value(brew.teaId),
      bagShares: Value(brew.bagShares),
      basedOnBrewId: Value(brew.basedOnBrewId),
      flavors: Value(brew.flavors),
    );
  }

  Brew _toDomain(BrewRow row) => Brew(
    id: row.id,
    brewedAt: row.brewedAt,
    doseG: row.doseG,
    // The table's check guarantees each method's main value is there.
    details: switch (row.method) {
      BrewMethod.espresso => EspressoDetails(
        yieldG: row.yieldG!,
        shotTimeS: row.shotTimeS,
        pressureBar: row.pressureBar,
        preinfusionS: row.preinfusionS,
      ),
      BrewMethod.pourOver => PourOverDetails(
        waterG: row.waterG!,
        bloomWaterG: row.bloomWaterG,
        bloomS: row.bloomS,
        pours: row.pours,
        totalTimeS: row.totalTimeS,
      ),
      BrewMethod.tea => TeaDetails(
        waterG: row.waterG!,
        steepS: row.steepS,
        vessel: row.vessel,
        additions: row.additions,
      ),
      BrewMethod.gongfu => GongfuDetails(
        vesselMl: row.waterG!,
        rinse: row.rinse ?? false,
        steeps: row.steeps,
      ),
      BrewMethod.drip => DripDetails(
        waterG: row.waterG!,
        brewTimeS: row.totalTimeS,
        machine: row.machine,
      ),
      BrewMethod.frenchPress => FrenchPressDetails(
        waterG: row.waterG!,
        steepS: row.totalTimeS,
      ),
      BrewMethod.aeroPress => AeroPressDetails(
        waterG: row.waterG!,
        brewTimeS: row.totalTimeS,
        inverted: row.inverted ?? false,
      ),
      BrewMethod.coldBrew => ColdBrewDetails(
        waterG: row.waterG!,
        steepS: row.totalTimeS,
        concentrate: row.concentrate ?? false,
        dilutionG: row.dilutionG,
      ),
    },
    grindSetting: row.grindSetting,
    waterTempC: row.waterTempC,
    rating: row.rating,
    taste: row.taste,
    notes: row.notes,
    beanId: row.beanId,
    teaId: row.teaId,
    bagShares: row.bagShares,
    basedOnBrewId: row.basedOnBrewId,
    flavors: row.flavors,
  );
}
