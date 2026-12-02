/// The target shot time: 25 to 30 seconds, the usual espresso window.
const targetShotSeconds = (min: 25, max: 30);

/// How a shot time compares with the target.
enum TimerZone { under, inRange, over }

/// Where [elapsed] falls against the target. Whole seconds count: 30.9 s is
/// still "30 s".
TimerZone timerZone(Duration elapsed) {
  final seconds = elapsed.inSeconds;
  if (seconds < targetShotSeconds.min) return TimerZone.under;
  if (seconds > targetShotSeconds.max) return TimerZone.over;
  return TimerZone.inRange;
}

/// The time as `m:ss`, e.g. `0:07` or `1:05`. Never negative.
String formatTimer(Duration elapsed) {
  final total = elapsed.isNegative ? 0 : elapsed.inSeconds;
  final minutes = total ~/ 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
