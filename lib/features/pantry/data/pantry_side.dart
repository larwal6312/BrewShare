import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../brews/domain/brew_method.dart';

/// Where the Pantry's Coffee / Tea choice is kept between launches. Tests use
/// a fake.
abstract class PantrySideStore {
  /// The side last shown, or null if none was saved.
  Future<DrinkKind?> load();
  Future<void> save(DrinkKind side);
}

class PrefsPantrySideStore implements PantrySideStore {
  const PrefsPantrySideStore();

  static const _key = 'pantry_side';

  /// Damaged or missing data reads as "nothing saved".
  @override
  Future<DrinkKind?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(_key);
      for (final kind in DrinkKind.values) {
        if (kind.name == name) return kind;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(DrinkKind side) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, side.name);
  }
}

final pantrySideStoreProvider = Provider<PantrySideStore>(
  (ref) => const PrefsPantrySideStore(),
);

/// Which side of the Pantry is shown: coffee (beans) or tea. Starts on coffee
/// until the saved choice has loaded.
class PantrySide extends Notifier<DrinkKind> {
  /// Set once the user has picked a side, so a slow load can't undo it.
  bool _picked = false;

  @override
  DrinkKind build() {
    _load();
    return DrinkKind.coffee;
  }

  Future<void> _load() async {
    DrinkKind? saved;
    try {
      saved = await ref.read(pantrySideStoreProvider).load();
    } catch (_) {
      return;
    }
    if (!ref.mounted || _picked || saved == null) return;
    state = saved;
  }

  /// Show [side], and remember it for next time.
  Future<void> show(DrinkKind side) async {
    _picked = true;
    state = side;
    try {
      await ref.read(pantrySideStoreProvider).save(side);
    } catch (_) {
      // Shown for this session at least.
    }
  }
}

final pantrySideProvider = NotifierProvider<PantrySide, DrinkKind>(
  PantrySide.new,
);
