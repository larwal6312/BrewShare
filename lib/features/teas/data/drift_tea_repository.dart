import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/tea.dart';
import '../domain/tea_repository.dart';

/// [TeaRepository] backed by the local drift database.
class DriftTeaRepository implements TeaRepository {
  DriftTeaRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Future<void> add(Tea tea) async {
    final now = _now();
    await _db
        .into(_db.teas)
        .insert(
          TeasCompanion.insert(
            id: tea.id,
            name: tea.name,
            type: Value.absentIfNull(tea.type),
            vendor: Value.absentIfNull(tea.vendor),
            origin: Value.absentIfNull(tea.origin),
            harvestYear: Value.absentIfNull(tea.harvestYear),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  @override
  Stream<List<Tea>> watchAll() {
    final query = _db.select(_db.teas)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.name.collate(Collate.noCase)),
        // Same name: the one added first comes first.
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    return query.watch().map((rows) => rows.map(_toTea).toList());
  }

  @override
  Future<void> update(Tea tea) async {
    final changed =
        await (_db.update(
          _db.teas,
        )..where((t) => t.id.equals(tea.id) & t.deletedAt.isNull())).write(
          TeasCompanion(
            name: Value(tea.name),
            // Value(null), not absent: a cleared field must be cleared.
            type: Value(tea.type),
            vendor: Value(tea.vendor),
            origin: Value(tea.origin),
            harvestYear: Value(tea.harvestYear),
            updatedAt: Value(_now()),
          ),
        );
    if (changed == 0) {
      throw StateError('No tea with id ${tea.id} to update');
    }
  }

  @override
  Future<void> delete(String id) async {
    final now = _now();
    await (_db.update(_db.teas)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .write(TeasCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(
      _db.teas,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNotNull())).write(
      TeasCompanion(deletedAt: const Value(null), updatedAt: Value(_now())),
    );
  }

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) {
    return (_db.delete(_db.teas)..where(
          (t) =>
              t.deletedAt.isNotNull() & t.deletedAt.isSmallerThanValue(cutoff),
        ))
        .go();
  }

  Tea _toTea(TeaRow row) => Tea(
    id: row.id,
    name: row.name,
    type: row.type,
    vendor: row.vendor,
    origin: row.origin,
    harvestYear: row.harvestYear,
  );
}
