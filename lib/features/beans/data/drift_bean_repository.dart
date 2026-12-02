import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/bag.dart';
import '../domain/bean.dart';
import '../domain/bean_repository.dart';

/// [BeanRepository] backed by the local drift database.
class DriftBeanRepository implements BeanRepository {
  DriftBeanRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  BagsCompanion _newBag(Bag bag, DateTime now) => BagsCompanion.insert(
    id: bag.id,
    beanId: bag.beanId,
    roastDate: Value.absentIfNull(bag.roastDate),
    sizeG: Value.absentIfNull(bag.sizeG),
    createdAt: bag.addedAt,
    updatedAt: now,
  );

  @override
  Future<void> add(Bean bean, Bag firstBag) {
    return _db.transaction(() async {
      final now = _now();
      await _db
          .into(_db.beans)
          .insert(
            BeansCompanion.insert(
              id: bean.id,
              name: bean.name,
              roaster: Value.absentIfNull(bean.roaster),
              origin: Value.absentIfNull(bean.origin),
              roastLevel: Value.absentIfNull(bean.roastLevel),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _db.into(_db.bags).insert(_newBag(firstBag, now));
    });
  }

  @override
  Stream<List<Bean>> watchAll() {
    final query = _db.select(_db.beans)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.watch().map((rows) => rows.map(_toBean).toList());
  }

  @override
  Future<void> update(Bean bean) async {
    final changed =
        await (_db.update(
          _db.beans,
        )..where((t) => t.id.equals(bean.id) & t.deletedAt.isNull())).write(
          BeansCompanion(
            name: Value(bean.name),
            // Value(null), not absent: a cleared field must be cleared.
            roaster: Value(bean.roaster),
            origin: Value(bean.origin),
            roastLevel: Value(bean.roastLevel),
            updatedAt: Value(_now()),
          ),
        );
    if (changed == 0) {
      throw StateError('No bean with id ${bean.id} to update');
    }
  }

  @override
  Future<void> delete(String id) {
    return _db.transaction(() async {
      final now = _now();
      final changed =
          await (_db.update(
            _db.beans,
          )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
            BeansCompanion(deletedAt: Value(now), updatedAt: Value(now)),
          );
      if (changed == 0) return;
      await (_db.update(_db.bags)
            ..where((t) => t.beanId.equals(id) & t.deletedAt.isNull()))
          .write(BagsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
    });
  }

  @override
  Future<void> restore(String id) {
    return _db.transaction(() async {
      final row =
          await (_db.select(_db.beans)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNotNull()))
              .getSingleOrNull();
      if (row == null) return;
      final now = _now();
      // Only the bags that went with the bean: they share its deletion time.
      await (_db.update(_db.bags)..where(
            (t) => t.beanId.equals(id) & t.deletedAt.equals(row.deletedAt!),
          ))
          .write(
            BagsCompanion(deletedAt: const Value(null), updatedAt: Value(now)),
          );
      await (_db.update(_db.beans)..where((t) => t.id.equals(id))).write(
        BeansCompanion(deletedAt: const Value(null), updatedAt: Value(now)),
      );
    });
  }

  @override
  Stream<List<Bag>> watchBags() {
    final query = _db.select(_db.bags)..where((t) => t.deletedAt.isNull());
    return query.watch().map((rows) => rows.map(_toBag).toList());
  }

  @override
  Future<List<Bag>> getBags() async {
    final rows = await (_db.select(
      _db.bags,
    )..where((t) => t.deletedAt.isNull())).get();
    return rows.map(_toBag).toList();
  }

  @override
  Future<void> addBag(Bag bag) async {
    await _db.into(_db.bags).insert(_newBag(bag, _now()));
  }

  @override
  Future<void> updateBag(Bag bag) async {
    final changed =
        await (_db.update(
          _db.bags,
        )..where((t) => t.id.equals(bag.id) & t.deletedAt.isNull())).write(
          BagsCompanion(
            beanId: Value(bag.beanId),
            roastDate: Value(bag.roastDate),
            sizeG: Value(bag.sizeG),
            updatedAt: Value(_now()),
          ),
        );
    if (changed == 0) {
      throw StateError('No bag with id ${bag.id} to update');
    }
  }

  @override
  Future<void> deleteBag(String id) async {
    final now = _now();
    await (_db.update(_db.bags)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .write(BagsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  }

  @override
  Future<void> restoreBag(String id) async {
    await (_db.update(
      _db.bags,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNotNull())).write(
      BagsCompanion(deletedAt: const Value(null), updatedAt: Value(_now())),
    );
  }

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) {
    return _db.transaction(() async {
      final bags =
          await (_db.delete(_db.bags)..where(
                (t) =>
                    t.deletedAt.isNotNull() &
                    t.deletedAt.isSmallerThanValue(cutoff),
              ))
              .go();
      final beans =
          await (_db.delete(_db.beans)..where(
                (t) =>
                    t.deletedAt.isNotNull() &
                    t.deletedAt.isSmallerThanValue(cutoff),
              ))
              .go();
      return bags + beans;
    });
  }

  Bean _toBean(BeanRow row) => Bean(
    id: row.id,
    name: row.name,
    roaster: row.roaster,
    origin: row.origin,
    roastLevel: row.roastLevel,
  );

  Bag _toBag(BagRow row) => Bag(
    id: row.id,
    beanId: row.beanId,
    addedAt: row.createdAt,
    roastDate: row.roastDate,
    sizeG: row.sizeG,
  );
}
