import 'package:brewshare/features/guide/data/guide_progress.dart';

/// In-memory [GuideStore]: starts with [saved] and records what is saved.
class FakeGuideStore implements GuideStore {
  FakeGuideStore([Set<String> saved = const {}]) : saved = {...saved};

  /// A guide that has been fully seen, for tests of the app itself.
  FakeGuideStore.allSeen() : saved = {...GuideStep.all};

  Set<String> saved;
  final saves = <Set<String>>[];

  @override
  Future<Set<String>> load() async => {...saved};

  @override
  Future<void> save(Set<String> seen) async {
    saves.add({...seen});
    saved = {...seen};
  }
}
