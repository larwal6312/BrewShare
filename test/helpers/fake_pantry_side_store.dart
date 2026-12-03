import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';

/// In-memory [PantrySideStore]: starts with [saved] and records what is
/// saved.
class FakePantrySideStore implements PantrySideStore {
  FakePantrySideStore([this.saved]);

  DrinkKind? saved;
  final saves = <DrinkKind>[];

  @override
  Future<DrinkKind?> load() async => saved;

  @override
  Future<void> save(DrinkKind side) async {
    saves.add(side);
    saved = side;
  }
}
