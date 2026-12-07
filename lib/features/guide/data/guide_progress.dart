import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../beans/data/bean_providers.dart';
import '../../brews/data/brew_providers.dart';
import '../../teas/data/tea_providers.dart';

/// The parts of the first-open guide that show once, by id.
abstract final class GuideStep {
  /// The three welcome pages.
  static const welcome = 'welcome';

  /// The tip above the Log form, before the first brew.
  static const logTip = 'log-tip';

  /// The tip on the Diary after the first brew.
  static const diaryTip = 'diary-tip';

  static const all = {welcome, logTip, diaryTip};
}

/// Where the parts of the guide already shown are kept between launches.
/// Tests use a fake.
abstract class GuideStore {
  Future<Set<String>> load();
  Future<void> save(Set<String> seen);
}

class PrefsGuideStore implements GuideStore {
  const PrefsGuideStore();

  static const _key = 'guide_seen';

  /// Damaged or missing data reads as "nothing seen yet".
  @override
  Future<Set<String>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return {...?prefs.getStringList(_key)};
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> save(Set<String> seen) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, seen.toList()..sort());
  }
}

final guideStoreProvider = Provider<GuideStore>(
  (ref) => const PrefsGuideStore(),
);

/// Which parts of the guide have been shown, and whether that has been read
/// from storage yet. Nothing may be decided before [loaded]: until then "not
/// seen" could just mean "not read yet".
class GuideState {
  const GuideState({this.loaded = false, this.seen = const {}});

  final bool loaded;
  final Set<String> seen;

  bool hasSeen(String step) => seen.contains(step);
}

class GuideProgress extends Notifier<GuideState> {
  Future<void>? _loading;

  @override
  GuideState build() {
    // A turn later: `state` doesn't exist until build returns.
    _loading = Future<void>.microtask(_load);
    return const GuideState();
  }

  Future<void> _load() async {
    Set<String> saved;
    try {
      saved = await ref.read(guideStoreProvider).load();
    } catch (_) {
      saved = {};
    }
    if (!ref.mounted) return;
    // Anything marked while loading is kept along with what was saved.
    state = GuideState(loaded: true, seen: {...saved, ...state.seen});
  }

  /// [step] has been shown (or dismissed), and is not shown again.
  Future<void> markSeen(String step) => _mark({step});

  /// The whole guide is done with: for someone who was using the app before
  /// the guide existed.
  Future<void> markAllSeen() => _mark(GuideStep.all);

  Future<void> _mark(Set<String> steps) async {
    state = GuideState(loaded: state.loaded, seen: {...state.seen, ...steps});
    // Saved after the stored value has been read, so it isn't overwritten.
    await _loading;
    if (!ref.mounted) return;
    try {
      await ref.read(guideStoreProvider).save(state.seen);
    } catch (_) {
      // Counted as seen for this session at least.
    }
  }
}

final guideProgressProvider = NotifierProvider<GuideProgress, GuideState>(
  GuideProgress.new,
);

/// What the app should do about the welcome pages on this launch.
enum WelcomeDecision {
  /// Still reading what is needed to decide: show nothing yet.
  undecided,

  /// First open: show the welcome pages.
  show,

  /// Someone who already has brews, beans or teas, from before the guide
  /// existed: never show it.
  existingUser,

  /// Already shown.
  seen,
}

final welcomeDecisionProvider = Provider<WelcomeDecision>((ref) {
  final guide = ref.watch(guideProgressProvider);
  if (!guide.loaded) return WelcomeDecision.undecided;
  if (guide.hasSeen(GuideStep.welcome)) return WelcomeDecision.seen;

  final brews = ref.watch(brewsProvider);
  final beans = ref.watch(beansProvider);
  final teas = ref.watch(teasProvider);
  // A list that failed to load must not block the app behind a spinner.
  if (brews.hasError || beans.hasError || teas.hasError) {
    return WelcomeDecision.seen;
  }
  if (!brews.hasValue || !beans.hasValue || !teas.hasValue) {
    return WelcomeDecision.undecided;
  }
  final hasData =
      brews.requireValue.isNotEmpty ||
      beans.requireValue.isNotEmpty ||
      teas.requireValue.isNotEmpty;
  return hasData ? WelcomeDecision.existingUser : WelcomeDecision.show;
});
