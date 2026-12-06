import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

import '../../../core/clock/clock_provider.dart';
import 'shot_timer.dart';

/// What the steep timer is doing: a stopwatch ([clock]) and the time it
/// counts down from ([targetS]), fixed when it starts.
class SteepTimerState {
  const SteepTimerState({
    this.clock = const ShotTimerState.idle(),
    this.targetS,
    this.alerted = false,
  });

  /// How long the leaves have been steeping, stored as a start time so it
  /// stays right while the screen is off.
  final ShotTimerState clock;

  /// The countdown's length in seconds. Null until started.
  final int? targetS;

  /// Whether the "time's up" alert has gone off for this steep.
  final bool alerted;

  bool get isIdle => clock.isIdle;
  bool get isRunning => clock.isRunning;
  bool get isStopped => clock.isStopped;

  /// How long it has steeped as of [now], or the final time once stopped.
  Duration elapsedAt(DateTime now) => clock.elapsedAt(now);

  /// Time left as of [now]; negative once past the target. Null until
  /// started.
  Duration? remainingAt(DateTime now) =>
      targetS == null ? null : Duration(seconds: targetS!) - elapsedAt(now);
}

/// Tells you the steep is done. Swapped for a fake in tests.
abstract class SteepAlert {
  Future<void> ring();
}

/// Vibrates the phone in three pulses and plays its notification sound.
class DeviceSteepAlert implements SteepAlert {
  const DeviceSteepAlert({this.buzz = vibratePulses, this.chime = playChime});

  /// Vibrates. Swapped in tests.
  final Future<void> Function() buzz;

  /// Plays a sound. Swapped in tests.
  final Future<void> Function() chime;

  // The timer works without these, so a failure is ignored, and one failing
  // never stops the other.
  @override
  Future<void> ring() async {
    await Future.wait([_quietly(buzz), _quietly(chime)]);
  }

  static Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }
}

/// Three 400 ms pulses: long enough to feel through a pocket or a table.
const steepAlertPattern = [0, 400, 200, 400, 200, 400];

Future<void> vibratePulses() => Vibration.vibrate(pattern: steepAlertPattern);

/// Where the Android side plays the chime (see `MainActivity.kt`).
const chimeChannel = MethodChannel('brewshare/chime');

/// The phone's own notification sound, at the notification volume, once.
Future<void> playChime() => chimeChannel.invokeMethod<void>('play');

final steepAlertProvider = Provider<SteepAlert>(
  (ref) => const DeviceSteepAlert(),
);

/// The steep timer, for tea and for coffee that steeps: counts down from a target, alerts once at 0:00 and
/// keeps counting past it, so an over-steep shows.
class SteepTimer extends Notifier<SteepTimerState> {
  Timer? _check;

  @override
  SteepTimerState build() {
    ref.onDispose(_stopChecking);
    return const SteepTimerState();
  }

  /// Start counting down [targetS] seconds from now. Ignored if running.
  void start(int targetS) {
    if (state.isRunning) return;
    state = SteepTimerState(
      clock: ShotTimerState.running(ref.read(nowProvider)()),
      targetS: targetS,
    );
    ref.read(screenAwakeProvider).keepOn();
    _check = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => checkAlert(),
    );
  }

  /// Rings the alert if the time is up and it hasn't rung for this steep.
  /// Runs a few times a second while the timer runs.
  void checkAlert() {
    if (!state.isRunning || state.alerted) return;
    final remaining = state.remainingAt(ref.read(nowProvider)());
    if (remaining == null || remaining > Duration.zero) return;
    state = SteepTimerState(
      clock: state.clock,
      targetS: state.targetS,
      alerted: true,
    );
    ref.read(steepAlertProvider).ring();
  }

  /// Stop and keep the time. Ignored unless running.
  void stop() {
    if (!state.isRunning) return;
    _stopChecking();
    state = SteepTimerState(
      clock: ShotTimerState.stopped(state.elapsedAt(ref.read(nowProvider)())),
      targetS: state.targetS,
      alerted: state.alerted,
    );
    ref.read(screenAwakeProvider).allowSleep();
  }

  /// Back to the start, from any state.
  void reset() {
    _stopChecking();
    if (state.isRunning) ref.read(screenAwakeProvider).allowSleep();
    state = const SteepTimerState();
  }

  void _stopChecking() {
    _check?.cancel();
    _check = null;
  }
}

final steepTimerProvider = NotifierProvider<SteepTimer, SteepTimerState>(
  SteepTimer.new,
);

/// The same countdown for coffee that steeps (French press and AeroPress).
/// It is its own timer, so a tea steep and a coffee brew never share a clock.
final brewTimerProvider = NotifierProvider<SteepTimer, SteepTimerState>(
  SteepTimer.new,
);
