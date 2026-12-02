import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/clock/clock_provider.dart';

/// What the shot timer is doing.
///
/// It stores when the shot started, not a running count, so it stays right
/// while the screen is off or the app is in the background.
class ShotTimerState {
  const ShotTimerState._({this.startedAt, this.elapsed});

  /// Not started.
  const ShotTimerState.idle() : this._();

  /// Running since [startedAt].
  const ShotTimerState.running(DateTime startedAt)
    : this._(startedAt: startedAt);

  /// Stopped after [elapsed].
  const ShotTimerState.stopped(Duration elapsed) : this._(elapsed: elapsed);

  final DateTime? startedAt;
  final Duration? elapsed;

  bool get isIdle => startedAt == null && elapsed == null;
  bool get isRunning => startedAt != null;
  bool get isStopped => elapsed != null;

  /// How long the shot has run as of [now], or the final time once stopped.
  Duration elapsedAt(DateTime now) {
    if (elapsed != null) return elapsed!;
    if (startedAt == null) return Duration.zero;
    final d = now.difference(startedAt!);
    return d.isNegative ? Duration.zero : d;
  }
}

/// Keeps the screen awake while a shot is being timed. Swapped for a fake in
/// tests.
abstract class ScreenAwake {
  Future<void> keepOn();
  Future<void> allowSleep();
}

class WakelockScreenAwake implements ScreenAwake {
  const WakelockScreenAwake();

  // The timer works without this, so a failure here is ignored.
  @override
  Future<void> keepOn() async {
    try {
      await WakelockPlus.enable();
    } catch (_) {}
  }

  @override
  Future<void> allowSleep() async {
    try {
      await WakelockPlus.disable();
    } catch (_) {}
  }
}

final screenAwakeProvider = Provider<ScreenAwake>(
  (ref) => const WakelockScreenAwake(),
);

class ShotTimer extends Notifier<ShotTimerState> {
  @override
  ShotTimerState build() => const ShotTimerState.idle();

  /// Start timing from now. Ignored if already running.
  void start() {
    if (state.isRunning) return;
    state = ShotTimerState.running(ref.read(nowProvider)());
    ref.read(screenAwakeProvider).keepOn();
  }

  /// Stop and keep the time. Ignored unless running.
  void stop() {
    if (!state.isRunning) return;
    state = ShotTimerState.stopped(state.elapsedAt(ref.read(nowProvider)()));
    ref.read(screenAwakeProvider).allowSleep();
  }

  /// Back to zero, from any state.
  void reset() {
    if (state.isRunning) ref.read(screenAwakeProvider).allowSleep();
    state = const ShotTimerState.idle();
  }
}

final shotTimerProvider = NotifierProvider<ShotTimer, ShotTimerState>(
  ShotTimer.new,
);

/// The pour-over's own stopwatch, kept apart from the espresso one so a timer
/// left running on one method never shows up on the other.
final pourOverTimerProvider = NotifierProvider<ShotTimer, ShotTimerState>(
  ShotTimer.new,
);
