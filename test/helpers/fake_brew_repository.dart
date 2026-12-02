import 'dart:async';

import 'package:brewshare/features/brews/domain/brew_repository.dart';
import 'package:brewshare/features/brews/domain/espresso_brew.dart';

/// In-memory [BrewRepository] for widget tests.
class FakeBrewRepository implements BrewRepository {
  FakeBrewRepository([
    Iterable<EspressoBrew> initial = const [],
    DateTime Function()? now,
  ]) : _clock = now ?? DateTime.now {
    _brews.addAll(initial);
  }

  final DateTime Function() _clock;
  final _deletedAt = <String, DateTime>{};

  final _brews = <EspressoBrew>[];
  final _changes = StreamController<List<EspressoBrew>>.broadcast();

  /// Everything saved so far, newest first. Synchronous, so widget tests can
  /// check it without waiting on a stream.
  List<EspressoBrew> get brews => List.unmodifiable(_sorted);

  List<EspressoBrew> get _sorted =>
      [..._brews]..sort((a, b) => b.brewedAt.compareTo(a.brewedAt));

  @override
  Future<void> add(EspressoBrew brew) async {
    _brews.add(brew);
    _changes.add(_sorted);
  }

  @override
  Future<List<EspressoBrew>> getAll() async => brews;

  @override
  Stream<EspressoBrew?> watchById(String id) {
    EspressoBrew? find() {
      for (final b in _brews) {
        if (b.id == id) return b;
      }
      return null;
    }

    return Stream.multi((controller) {
      controller.add(find());
      final sub = _changes.stream.listen((_) => controller.add(find()));
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Future<void> update(EspressoBrew brew) async {
    final i = _brews.indexWhere((b) => b.id == brew.id);
    if (i < 0) throw StateError('No brew with id ${brew.id} to update');
    _brews[i] = brew;
    _changes.add(_sorted);
  }

  final _deleted = <EspressoBrew>[];

  @override
  Future<void> restore(String id) async {
    final i = _deleted.indexWhere((b) => b.id == id);
    if (i < 0) return;
    final brew = _deleted.removeAt(i);
    _deletedAt.remove(id);
    _brews.add(brew);
    _changes.add(_sorted);
  }

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) async {
    final expired = _deleted
        .where((b) => _deletedAt[b.id]!.isBefore(cutoff))
        .toList();
    for (final b in expired) {
      _deleted.remove(b);
      _deletedAt.remove(b.id);
    }
    return expired.length;
  }

  @override
  Future<void> delete(String id) async {
    for (final b in _brews.where((b) => b.id == id)) {
      _deleted.add(b);
      _deletedAt[id] = _clock();
    }
    _brews.removeWhere((b) => b.id == id);
    _changes.add(_sorted);
  }

  @override
  Stream<List<EspressoBrew>> watchAll() {
    return Stream.multi((controller) {
      controller.add(_sorted);
      final sub = _changes.stream.listen(controller.add);
      controller.onCancel = sub.cancel;
    });
  }
}

/// A repository whose list never loads.
class NeverLoadingBrewRepository extends FakeBrewRepository {
  @override
  Stream<List<EspressoBrew>> watchAll() =>
      StreamController<List<EspressoBrew>>().stream;

  @override
  Stream<EspressoBrew?> watchById(String id) =>
      StreamController<EspressoBrew?>().stream;
}

/// A repository whose list fails to load.
class FailingBrewRepository extends FakeBrewRepository {
  @override
  Stream<List<EspressoBrew>> watchAll() => Stream.error(StateError('boom'));

  @override
  Stream<EspressoBrew?> watchById(String id) =>
      Stream.error(StateError('boom'));
}

/// Records clean-up calls, and can be told to fail.
class SpyBrewRepository extends FakeBrewRepository {
  SpyBrewRepository({this.purgeResult = 0, this.failOnPurge = false});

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
