import 'dart:async';

import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/domain/bean_repository.dart';

/// In-memory [BeanRepository] for widget tests. Behaves like the real one,
/// including deleting a bean's bags with it and bringing them back together.
class FakeBeanRepository implements BeanRepository {
  FakeBeanRepository([
    Iterable<Bean> beans = const [],
    Iterable<Bag> bags = const [],
    DateTime Function()? now,
  ]) : _clock = now ?? DateTime.now {
    _beans.addAll(beans);
    _bags.addAll(bags);
  }

  final DateTime Function() _clock;
  final _beans = <Bean>[];
  final _bags = <Bag>[];
  final _deletedBeans = <Bean>[];
  final _deletedBags = <Bag>[];
  final _beanDeletedAt = <String, DateTime>{};
  final _bagDeletedAt = <String, DateTime>{};
  final _changes = StreamController<void>.broadcast();

  /// Everything saved so far, most recently added first. Synchronous, so
  /// widget tests can check it without waiting on a stream.
  List<Bean> get beans => List.unmodifiable(_beans.reversed);

  /// Every live bag, in the order added.
  List<Bag> get bags => List.unmodifiable(_bags);

  /// Bags that have been deleted but not purged.
  List<Bag> get deletedBags => List.unmodifiable(_deletedBags);

  void _notify() => _changes.add(null);

  @override
  Future<void> add(Bean bean, Bag firstBag) async {
    if (_beans.any((b) => b.id == bean.id)) {
      throw StateError('Duplicate id ${bean.id}');
    }
    _beans.add(bean);
    _bags.add(firstBag);
    _notify();
  }

  @override
  Future<void> update(Bean bean) async {
    final i = _beans.indexWhere((b) => b.id == bean.id);
    if (i < 0) throw StateError('No bean with id ${bean.id} to update');
    _beans[i] = bean;
    _notify();
  }

  @override
  Future<void> delete(String id) async {
    final i = _beans.indexWhere((b) => b.id == id);
    if (i < 0) return;
    final now = _clock();
    _deletedBeans.add(_beans.removeAt(i));
    _beanDeletedAt[id] = now;
    for (final bag in _bags.where((b) => b.beanId == id).toList()) {
      _bags.remove(bag);
      _deletedBags.add(bag);
      _bagDeletedAt[bag.id] = now;
    }
    _notify();
  }

  @override
  Future<void> restore(String id) async {
    final i = _deletedBeans.indexWhere((b) => b.id == id);
    if (i < 0) return;
    final at = _beanDeletedAt.remove(id);
    _beans.add(_deletedBeans.removeAt(i));
    for (final bag in _deletedBags.where((b) => b.beanId == id).toList()) {
      if (_bagDeletedAt[bag.id] == at) {
        _deletedBags.remove(bag);
        _bagDeletedAt.remove(bag.id);
        _bags.add(bag);
      }
    }
    _notify();
  }

  @override
  Future<List<Bag>> getBags() async => bags;

  @override
  Future<void> addBag(Bag bag) async {
    if (_bags.any((b) => b.id == bag.id)) {
      throw StateError('Duplicate id ${bag.id}');
    }
    _bags.add(bag);
    _notify();
  }

  @override
  Future<void> updateBag(Bag bag) async {
    final i = _bags.indexWhere((b) => b.id == bag.id);
    if (i < 0) throw StateError('No bag with id ${bag.id} to update');
    _bags[i] = bag;
    _notify();
  }

  @override
  Future<void> deleteBag(String id) async {
    final i = _bags.indexWhere((b) => b.id == id);
    if (i < 0) return;
    _deletedBags.add(_bags.removeAt(i));
    _bagDeletedAt[id] = _clock();
    _notify();
  }

  @override
  Future<void> restoreBag(String id) async {
    final i = _deletedBags.indexWhere((b) => b.id == id);
    if (i < 0) return;
    _bagDeletedAt.remove(id);
    _bags.add(_deletedBags.removeAt(i));
    _notify();
  }

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) async {
    var removed = 0;
    for (final bean in _deletedBeans.toList()) {
      if (_beanDeletedAt[bean.id]!.isBefore(cutoff)) {
        _deletedBeans.remove(bean);
        _beanDeletedAt.remove(bean.id);
        removed++;
      }
    }
    for (final bag in _deletedBags.toList()) {
      if (_bagDeletedAt[bag.id]!.isBefore(cutoff)) {
        _deletedBags.remove(bag);
        _bagDeletedAt.remove(bag.id);
        removed++;
      }
    }
    return removed;
  }

  @override
  Stream<List<Bean>> watchAll() => Stream.multi((controller) {
    controller.add(beans);
    final sub = _changes.stream.listen((_) => controller.add(beans));
    controller.onCancel = sub.cancel;
  });

  @override
  Stream<List<Bag>> watchBags() => Stream.multi((controller) {
    controller.add(bags);
    final sub = _changes.stream.listen((_) => controller.add(bags));
    controller.onCancel = sub.cancel;
  });
}

/// A repository whose lists never load.
class NeverLoadingBeanRepository extends FakeBeanRepository {
  @override
  Stream<List<Bean>> watchAll() => StreamController<List<Bean>>().stream;

  @override
  Stream<List<Bag>> watchBags() => StreamController<List<Bag>>().stream;
}

/// A repository whose lists fail to load.
class FailingBeanRepository extends FakeBeanRepository {
  @override
  Stream<List<Bean>> watchAll() => Stream.error(StateError('boom'));

  @override
  Stream<List<Bag>> watchBags() => Stream.error(StateError('boom'));

  @override
  Future<List<Bag>> getBags() => Future.error(StateError('boom'));
}

/// A repository where saving fails.
class FailingAddBeanRepository extends FakeBeanRepository {
  @override
  Future<void> add(Bean bean, Bag firstBag) =>
      Future.error(StateError('disk full'));
}

/// Records clean-up calls, and can be told to fail.
class SpyBeanRepository extends FakeBeanRepository {
  SpyBeanRepository({this.purgeResult = 0, this.failOnPurge = false});

  final int purgeResult;
  final bool failOnPurge;
  final purgeCutoffs = <DateTime>[];

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) async {
    purgeCutoffs.add(cutoff);
    if (failOnPurge) throw StateError('purge failed');
    return purgeResult;
  }
}
