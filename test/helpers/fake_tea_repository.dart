import 'dart:async';

import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/domain/tea_repository.dart';

/// In-memory [TeaRepository] for widget tests. Behaves like the real one,
/// including listing by name and keeping deleted teas until purged.
class FakeTeaRepository implements TeaRepository {
  FakeTeaRepository([Iterable<Tea> teas = const [], DateTime Function()? now])
    : _clock = now ?? DateTime.now {
    _teas.addAll(teas);
  }

  final DateTime Function() _clock;
  final _teas = <Tea>[];
  final _deleted = <Tea>[];
  final _deletedAt = <String, DateTime>{};
  final _changes = StreamController<void>.broadcast();

  /// Every live tea by name, like [watchAll]. Synchronous, so widget tests
  /// can check it without waiting on a stream.
  List<Tea> get teas => List.unmodifiable(
    _teas.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
  );

  /// Teas that have been deleted but not purged.
  List<Tea> get deletedTeas => List.unmodifiable(_deleted);

  void _notify() => _changes.add(null);

  @override
  Future<void> add(Tea tea) async {
    if (_teas.any((t) => t.id == tea.id) ||
        _deleted.any((t) => t.id == tea.id)) {
      throw StateError('Duplicate id ${tea.id}');
    }
    _teas.add(tea);
    _notify();
  }

  @override
  Future<void> update(Tea tea) async {
    final i = _teas.indexWhere((t) => t.id == tea.id);
    if (i < 0) throw StateError('No tea with id ${tea.id} to update');
    _teas[i] = tea;
    _notify();
  }

  @override
  Future<void> delete(String id) async {
    final i = _teas.indexWhere((t) => t.id == id);
    if (i < 0) return;
    _deleted.add(_teas.removeAt(i));
    _deletedAt[id] = _clock();
    _notify();
  }

  @override
  Future<void> restore(String id) async {
    final i = _deleted.indexWhere((t) => t.id == id);
    if (i < 0) return;
    _deletedAt.remove(id);
    _teas.add(_deleted.removeAt(i));
    _notify();
  }

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) async {
    var removed = 0;
    for (final tea in _deleted.toList()) {
      if (_deletedAt[tea.id]!.isBefore(cutoff)) {
        _deleted.remove(tea);
        _deletedAt.remove(tea.id);
        removed++;
      }
    }
    return removed;
  }

  @override
  Stream<List<Tea>> watchAll() => Stream.multi((controller) {
    controller.add(teas);
    final sub = _changes.stream.listen((_) => controller.add(teas));
    controller.onCancel = sub.cancel;
  });
}

/// A repository whose list never loads.
class NeverLoadingTeaRepository extends FakeTeaRepository {
  @override
  Stream<List<Tea>> watchAll() => StreamController<List<Tea>>().stream;
}

/// A repository whose list fails to load.
class FailingTeaRepository extends FakeTeaRepository {
  @override
  Stream<List<Tea>> watchAll() => Stream.error(StateError('boom'));
}

/// Records clean-up calls, and can be told to fail.
class SpyTeaRepository extends FakeTeaRepository {
  SpyTeaRepository({this.purgeResult = 0, this.failOnPurge = false});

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
