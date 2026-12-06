import '../../brews/domain/brew_method.dart';
import '../../teas/domain/tea.dart';
import 'shot_timer_zone.dart';

/// The steep time the timer counts down from when none is entered and the
/// tea's type is unknown: 3 minutes, a middle-of-the-road western steep.
const defaultSteepSeconds = 180;

/// A usual western steep for each type of tea, in seconds.
int usualSteepSeconds(TeaType? type) => switch (type) {
  TeaType.green => 120,
  TeaType.white => 240,
  TeaType.oolong => 180,
  TeaType.black => 180,
  TeaType.puerh => 240,
  TeaType.herbal => 300,
  null => defaultSteepSeconds,
};

/// The time the steep timer should count down from: what was entered when it
/// is a valid steep (1 to 1800 s), otherwise the usual time for [type].
int steepTarget(int? entered, TeaType? type) =>
    entered != null && entered >= 1 && entered <= 1800
    ? entered
    : usualSteepSeconds(type);

/// A usual brew time for a coffee method that steeps, in seconds: 4 minutes
/// for a French press, 2 for an AeroPress. Other methods have none.
int? usualBrewSeconds(BrewMethod method) => switch (method) {
  BrewMethod.frenchPress => 240,
  BrewMethod.aeroPress => 120,
  _ => null,
};

/// The time the brew timer should count down from: what was entered when it
/// is a valid time (1 to 1800 s), otherwise the usual time for [method].
/// Null for a method with no usual time.
int? brewTarget(int? entered, BrewMethod method) =>
    entered != null && entered >= 1 && entered <= 1800
    ? entered
    : usualBrewSeconds(method);

/// The countdown as shown: `m:ss` left, rounded up so it reads the full time
/// at the start and `0:00` exactly when the time is up. Once over, `+m:ss`
/// past the target; the first second over still reads `0:00`.
String formatCountdown(Duration remaining) {
  if (!remaining.isNegative) {
    final seconds = (remaining.inMilliseconds + 999) ~/ 1000;
    return formatTimer(Duration(seconds: seconds));
  }
  final over = -remaining;
  if (over.inSeconds == 0) return '0:00';
  return '+${formatTimer(over)}';
}
