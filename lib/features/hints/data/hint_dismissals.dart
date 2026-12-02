import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../brews/data/brew_providers.dart';
import '../domain/dial_in_hint.dart';

/// Where "hint hidden" choices are kept between launches. Tests use a fake.
abstract class HintDismissalStore {
  /// Bean id to the id of the shot whose hint was hidden.
  Future<Map<String, String>> load();
  Future<void> save(Map<String, String> dismissals);
}

class PrefsHintDismissalStore implements HintDismissalStore {
  const PrefsHintDismissalStore();

  static const _key = 'hint_dismissals';

  /// Damaged or missing data reads as "nothing dismissed".
  @override
  Future<Map<String, String>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return {};
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final e in decoded.entries)
          if (e.key is String && e.value is String)
            e.key as String: e.value as String,
      };
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> save(Map<String, String> dismissals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(dismissals));
  }
}

final hintDismissalStoreProvider = Provider<HintDismissalStore>(
  (ref) => const PrefsHintDismissalStore(),
);

/// Which hints the user has hidden: for each bean, the shot whose hint was
/// hidden. The hint comes back when a newer shot of that bean is logged.
class HintDismissals extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() {
    _load();
    return const {};
  }

  Future<void> _load() async {
    final store = ref.read(hintDismissalStoreProvider);
    Map<String, String> saved;
    try {
      saved = await store.load();
    } catch (_) {
      return;
    }
    if (!ref.mounted) return;
    // Anything hidden while loading wins over what was saved.
    state = {...saved, ...state};
  }

  /// Hide the hint about [brewId] for [beanId].
  Future<void> dismiss(String beanId, String brewId) async {
    state = {...state, beanId: brewId};
    try {
      await ref.read(hintDismissalStoreProvider).save(state);
    } catch (_) {
      // Hidden for this session at least.
    }
  }
}

final hintDismissalsProvider =
    NotifierProvider<HintDismissals, Map<String, String>>(HintDismissals.new);

/// The hint for a bean from its shots, whether or not it was hidden. Null
/// until shots have loaded or when no shot has a taste.
final rawDialInHintProvider = Provider.family<DialInHint?, String>((
  ref,
  beanId,
) {
  final shots = ref.watch(brewsProvider).value ?? const [];
  return dialInHint([
    for (final s in shots)
      if (s.beanId == beanId) s,
  ]);
});

/// The hint to show on the Log tab: [rawDialInHintProvider] unless the user
/// hid it and no newer shot has been logged since.
final dialInHintProvider = Provider.family<DialInHint?, String>((ref, beanId) {
  final hint = ref.watch(rawDialInHintProvider(beanId));
  if (hint == null) return null;
  final hidden = ref.watch(hintDismissalsProvider)[beanId];
  return hidden == hint.forBrewId ? null : hint;
});
