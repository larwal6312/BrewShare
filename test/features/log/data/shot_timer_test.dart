import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/features/log/data/shot_timer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeScreenAwake implements ScreenAwake {
  final calls = <String>[];
  @override
  Future<void> keepOn() async => calls.add('on');
  @override
  Future<void> allowSleep() async => calls.add('off');
}

void main() {
  late DateTime now;
  late FakeScreenAwake awake;
  late ProviderContainer container;

  ShotTimer timer() => container.read(shotTimerProvider.notifier);
  ShotTimerState state() => container.read(shotTimerProvider);

  setUp(() {
    now = DateTime(2026, 12, 1, 8);
    awake = FakeScreenAwake();
    container = ProviderContainer(
      overrides: [
        nowProvider.overrideWithValue(() => now),
        screenAwakeProvider.overrideWithValue(awake),
      ],
    );
    addTearDown(container.dispose);
  });

  group('ShotTimerState', () {
    test('idle has no time', () {
      const s = ShotTimerState.idle();
      expect(s.isIdle, isTrue);
      expect(s.isRunning, isFalse);
      expect(s.isStopped, isFalse);
      expect(s.elapsedAt(DateTime(2030)), Duration.zero);
    });

    test('running measures from the start', () {
      final s = ShotTimerState.running(DateTime(2026, 12, 1, 8));
      expect(s.isRunning, isTrue);
      expect(
        s.elapsedAt(DateTime(2026, 12, 1, 8, 0, 28)),
        const Duration(seconds: 28),
      );
    });

    test('a clock that went backwards reads zero', () {
      final s = ShotTimerState.running(DateTime(2026, 12, 1, 8));
      expect(s.elapsedAt(DateTime(2026, 12, 1, 7)), Duration.zero);
    });

    test('stopped keeps its time whatever the clock says', () {
      const s = ShotTimerState.stopped(Duration(seconds: 27));
      expect(s.isStopped, isTrue);
      expect(s.elapsedAt(DateTime(2099)), const Duration(seconds: 27));
    });
  });

  group('ShotTimer', () {
    test('starts idle', () {
      expect(state().isIdle, isTrue);
    });

    test('start runs from now and keeps the screen on', () {
      timer().start();

      expect(state().isRunning, isTrue);
      expect(state().startedAt, now);
      expect(awake.calls, ['on']);
    });

    test('start while running does not restart it', () {
      timer().start();
      now = now.add(const Duration(seconds: 10));

      timer().start();

      expect(state().startedAt, DateTime(2026, 12, 1, 8));
      expect(awake.calls, ['on']);
    });

    test('stop keeps the elapsed time and lets the screen sleep', () {
      timer().start();
      now = now.add(const Duration(seconds: 27, milliseconds: 400));

      timer().stop();

      expect(state().isStopped, isTrue);
      expect(state().elapsed, const Duration(seconds: 27, milliseconds: 400));
      expect(awake.calls, ['on', 'off']);
    });

    test('stop when not running does nothing', () {
      timer().stop();
      expect(state().isIdle, isTrue);

      timer().start();
      timer().stop();
      final stopped = state().elapsed;
      now = now.add(const Duration(seconds: 5));
      timer().stop();
      expect(state().elapsed, stopped);
      expect(awake.calls, ['on', 'off']);
    });

    test('start after stopping begins a new shot', () {
      timer().start();
      now = now.add(const Duration(seconds: 20));
      timer().stop();
      now = now.add(const Duration(minutes: 1));

      timer().start();

      expect(state().isRunning, isTrue);
      expect(state().startedAt, now);
    });

    test('reset goes back to idle', () {
      timer().start();
      timer().stop();

      timer().reset();

      expect(state().isIdle, isTrue);
    });

    test('reset while running lets the screen sleep', () {
      timer().start();

      timer().reset();

      expect(state().isIdle, isTrue);
      expect(awake.calls, ['on', 'off']);
    });

    test('reset when idle does nothing else', () {
      timer().reset();
      expect(state().isIdle, isTrue);
      expect(awake.calls, isEmpty);
    });
  });

  group('pourOverTimerProvider', () {
    test('is a separate stopwatch from the shot timer', () {
      container.read(pourOverTimerProvider.notifier).start();
      now = now.add(const Duration(seconds: 190));
      container.read(pourOverTimerProvider.notifier).stop();

      expect(
        container.read(pourOverTimerProvider),
        isA<ShotTimerState>().having(
          (s) => s.elapsed,
          'elapsed',
          const Duration(seconds: 190),
        ),
      );
      expect(state().isIdle, isTrue, reason: 'the shot timer is untouched');
    });

    test('resetting one leaves the other running', () {
      timer().start();
      container.read(pourOverTimerProvider.notifier).start();

      container.read(pourOverTimerProvider.notifier).reset();

      expect(state().isRunning, isTrue);
      expect(container.read(pourOverTimerProvider).isIdle, isTrue);
    });
  });
}
