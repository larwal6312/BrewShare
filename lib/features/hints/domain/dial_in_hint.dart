import '../../brews/domain/brew.dart';
import '../../brews/domain/brew_method.dart';
import '../../brews/domain/taste.dart';

/// One thing to change on the next shot.
enum Lever {
  finerGrind('a finer grind'),
  coarserGrind('a coarser grind'),
  longerShot('a longer shot'),
  shorterShot('a shorter shot'),
  hotterBrew('a hotter brew'),
  coolerBrew('a cooler brew'),
  higherDose('a higher dose');

  const Lever(this.phrase);
  final String phrase;
}

/// What to try, most useful first, for each taste that needs fixing. Sour and
/// weak shots are under-extracted (extract more); bitter ones are
/// over-extracted (extract less).
const _plans = <Taste, List<Lever>>{
  Taste.sour: [Lever.finerGrind, Lever.longerShot, Lever.hotterBrew],
  Taste.weak: [Lever.finerGrind, Lever.higherDose],
  Taste.bitter: [Lever.coarserGrind, Lever.shorterShot, Lever.coolerBrew],
};

/// A suggestion for the next shot of a bean.
class DialInHint {
  const DialInHint({
    required this.forBrewId,
    required this.taste,
    required this.message,
    this.alsoTry = const [],
  });

  /// The shot the hint is about: the latest one with a taste.
  final String forBrewId;
  final Taste taste;

  /// The main suggestion, one sentence.
  final String message;

  /// Other changes worth trying, or empty.
  final List<Lever> alsoTry;

  /// "Or try a longer shot or a hotter brew.", or null when there's nothing
  /// else to suggest.
  String? get alsoTryText => alsoTry.isEmpty
      ? null
      : 'Or try ${alsoTry.map((l) => l.phrase).join(' or ')}.';

  @override
  bool operator ==(Object other) =>
      other is DialInHint &&
      other.forBrewId == forBrewId &&
      other.taste == taste &&
      other.message == message &&
      _sameLevers(other.alsoTry, alsoTry);

  @override
  int get hashCode =>
      Object.hash(forBrewId, taste, message, Object.hashAll(alsoTry));

  @override
  String toString() => 'DialInHint($forBrewId, $message, $alsoTry)';
}

bool _sameLevers(List<Lever> a, List<Lever> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// How many recent shots (with a taste) are looked at.
const hintLookback = 3;

/// The hint for the next shot of a bean, from that bean's [shots] (any
/// order), or null when none of them has a taste.
///
/// Only espresso shots count: the rules are written for espresso, so other
/// brews of the bean (pour-overs) are left out.
///
/// Balanced means keep it. Otherwise the usual fix is suggested, skipping
/// changes already tried between the previous shot and the latest one when
/// both tasted the same.
DialInHint? dialInHint(List<Brew> shots) {
  final tasted =
      shots
          .where((s) => s.method == BrewMethod.espresso && s.taste != null)
          .toList()
        ..sort((a, b) => b.brewedAt.compareTo(a.brewedAt));
  if (tasted.isEmpty) return null;
  final recent = tasted.take(hintLookback).toList();
  final latest = recent.first;
  final taste = latest.taste!;
  final word = taste.label.toLowerCase();

  if (taste == Taste.balanced) {
    return DialInHint(
      forBrewId: latest.id,
      taste: taste,
      message: 'Last shot was balanced. Repeat it to lock it in.',
    );
  }

  // A taste with no rules (a tea taste on a shot) gets no hint.
  final plan = _plans[taste];
  if (plan == null) return null;
  final previous = _previousShot(latest, recent);
  final stillTheSame = previous != null && previous.taste == taste;
  final tried = stillTheSame
      ? plan.where((l) => _wasTried(l, previous, latest)).toList()
      : <Lever>[];
  final untried = plan.where((l) => !tried.contains(l)).toList();

  if (untried.isEmpty) {
    return DialInHint(
      forBrewId: latest.id,
      taste: taste,
      message:
          'Still $word after the usual changes. Check how fresh the beans '
          'are, or try a new bag.',
    );
  }
  final next = untried.first;
  final message = tried.isEmpty
      ? 'Last shot was $word. Try ${next.phrase}.'
      : 'Still $word. You already tried ${tried.map((l) => l.phrase).join(' and ')}, '
            'so try ${next.phrase}.';
  return DialInHint(
    forBrewId: latest.id,
    taste: taste,
    message: message,
    alsoTry: untried.skip(1).toList(),
  );
}

/// The shot [latest] was made from, if it is among [recent]; otherwise the
/// one before it.
Brew? _previousShot(Brew latest, List<Brew> recent) {
  final basedOn = latest.basedOnBrewId;
  if (basedOn != null) {
    for (final s in recent) {
      if (s.id == basedOn) return s;
    }
  }
  return recent.length > 1 ? recent[1] : null;
}

/// Whether [latest] moved [lever] compared with [previous].
///
/// Grind is free text and its direction depends on the grinder, so any change
/// counts as trying it.
bool _wasTried(Lever lever, Brew previous, Brew latest) {
  switch (lever) {
    case Lever.finerGrind:
    case Lever.coarserGrind:
      return latest.grindSetting != previous.grindSetting;
    case Lever.longerShot:
      return _moved(
            previous.espresso?.yieldG,
            latest.espresso?.yieldG,
            up: true,
          ) ||
          _moved(
            previous.espresso?.shotTimeS,
            latest.espresso?.shotTimeS,
            up: true,
          );
    case Lever.shorterShot:
      return _moved(
            previous.espresso?.yieldG,
            latest.espresso?.yieldG,
            up: false,
          ) ||
          _moved(
            previous.espresso?.shotTimeS,
            latest.espresso?.shotTimeS,
            up: false,
          );
    case Lever.hotterBrew:
      return _moved(previous.waterTempC, latest.waterTempC, up: true);
    case Lever.coolerBrew:
      return _moved(previous.waterTempC, latest.waterTempC, up: false);
    case Lever.higherDose:
      return _moved(previous.doseG, latest.doseG, up: true);
  }
}

bool _moved(num? before, num? after, {required bool up}) {
  if (before == null || after == null) return false;
  return up ? after > before : after < before;
}
