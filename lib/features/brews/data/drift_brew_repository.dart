import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/brew_repository.dart';
import '../domain/espresso_brew.dart';

/// [BrewRepository] backed by the local drift database.
class DriftBrewRepository implements BrewRepository {
  DriftBrewRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Future<void> add(EspressoBrew brew) async {
    final now = _now();
    await _db
        .into(_db.brews)
        .insert(
          BrewsCompanion.insert(
            id: brew.id,
            brewedAt: brew.brewedAt,
            doseG: brew.doseG,
            yieldG: brew.yieldG,
            shotTimeS: Value.absentIfNull(brew.shotTimeS),
            grindSetting: Value.absentIfNull(brew.grindSetting),
            waterTempC: Value.absentIfNull(brew.waterTempC),
            pressureBar: Value.absentIfNull(brew.pressureBar),
            preinfusionS: Value.absentIfNull(brew.preinfusionS),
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
  Future<List<EspressoBrew>> getAll() async {
    final query = _db.select(_db.brews)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.brewedAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return (await query.get()).map(_toDomain).toList();
  }

  @override
  Stream<List<EspressoBrew>> watchAll() {
    final query = _db.select(_db.brews)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.brewedAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<EspressoBrew?> watchById(String id) {
    final query = _db.select(_db.brews)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<void> update(EspressoBrew brew) async {
    final changed =
        await (_db.update(
          _db.brews,
        )..where((t) => t.id.equals(brew.id) & t.deletedAt.isNull())).write(
          BrewsCompanion(
            brewedAt: Value(brew.brewedAt),
            doseG: Value(brew.doseG),
            yieldG: Value(brew.yieldG),
            // Value(null), not absent: a cleared field must be cleared.
            shotTimeS: Value(brew.shotTimeS),
            grindSetting: Value(brew.grindSetting),
            waterTempC: Value(brew.waterTempC),
            pressureBar: Value(brew.pressureBar),
            preinfusionS: Value(brew.preinfusionS),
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

  EspressoBrew _toDomain(BrewRow row) => EspressoBrew(
    id: row.id,
    brewedAt: row.brewedAt,
    doseG: row.doseG,
    yieldG: row.yieldG,
    shotTimeS: row.shotTimeS,
    grindSetting: row.grindSetting,
    waterTempC: row.waterTempC,
    pressureBar: row.pressureBar,
    preinfusionS: row.preinfusionS,
    rating: row.rating,
    taste: row.taste,
    notes: row.notes,
    beanId: row.beanId,
    bagShares: row.bagShares,
    basedOnBrewId: row.basedOnBrewId,
    flavors: row.flavors,
  );
}
