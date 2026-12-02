import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/brew.dart';
import '../domain/brew_details.dart';
import '../domain/brew_repository.dart';

/// [BrewRepository] backed by the local drift database.
class DriftBrewRepository implements BrewRepository {
  DriftBrewRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Future<void> add(Brew brew) async {
    final espresso = _espressoOf(brew);
    final now = _now();
    await _db
        .into(_db.brews)
        .insert(
          BrewsCompanion.insert(
            id: brew.id,
            brewedAt: brew.brewedAt,
            doseG: brew.doseG,
            yieldG: espresso.yieldG,
            shotTimeS: Value.absentIfNull(espresso.shotTimeS),
            grindSetting: Value.absentIfNull(brew.grindSetting),
            waterTempC: Value.absentIfNull(brew.waterTempC),
            pressureBar: Value.absentIfNull(espresso.pressureBar),
            preinfusionS: Value.absentIfNull(espresso.preinfusionS),
            rating: Value.absentIfNull(brew.rating),
            taste: Value.absentIfNull(brew.taste),
            notes: Value.absentIfNull(brew.notes),
            beanId: Value.absentIfNull(brew.beanId),
            bagShares: Value(brew.bagShares),
            basedOnBrewId: Value(brew.basedOnBrewId),
            flavors: Value(brew.flavors),
            createdAt: now,
            updatedAt: now,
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
    final espresso = _espressoOf(brew);
    final changed =
        await (_db.update(
          _db.brews,
        )..where((t) => t.id.equals(brew.id) & t.deletedAt.isNull())).write(
          BrewsCompanion(
            brewedAt: Value(brew.brewedAt),
            doseG: Value(brew.doseG),
            yieldG: Value(espresso.yieldG),
            // Value(null), not absent: a cleared field must be cleared.
            shotTimeS: Value(espresso.shotTimeS),
            grindSetting: Value(brew.grindSetting),
            waterTempC: Value(brew.waterTempC),
            pressureBar: Value(espresso.pressureBar),
            preinfusionS: Value(espresso.preinfusionS),
            rating: Value(brew.rating),
            taste: Value(brew.taste),
            notes: Value(brew.notes),
            beanId: Value(brew.beanId),
            bagShares: Value(brew.bagShares),
            basedOnBrewId: Value(brew.basedOnBrewId),
            flavors: Value(brew.flavors),
            updatedAt: Value(_now()),
          ),
        );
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

  Brew _toDomain(BrewRow row) => Brew(
    id: row.id,
    brewedAt: row.brewedAt,
    doseG: row.doseG,
    details: EspressoDetails(
      yieldG: row.yieldG,
      shotTimeS: row.shotTimeS,
      pressureBar: row.pressureBar,
      preinfusionS: row.preinfusionS,
    ),
    grindSetting: row.grindSetting,
    waterTempC: row.waterTempC,
    rating: row.rating,
    taste: row.taste,
    notes: row.notes,
    beanId: row.beanId,
    bagShares: row.bagShares,
    basedOnBrewId: row.basedOnBrewId,
    flavors: row.flavors,
  );

  /// The espresso details of [brew]. The table only holds espresso until it
  /// gets pour-over columns, so anything else is refused rather than stored
  /// wrong.
  EspressoDetails _espressoOf(Brew brew) => switch (brew.details) {
    EspressoDetails d => d,
    PourOverDetails() => throw UnsupportedError(
      'Pour-over brews cannot be stored yet',
    ),
  };
}
