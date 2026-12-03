import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/features/log/data/shot_timer.dart';
import 'package:brewshare/features/log/data/steep_timer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shot_timer_test.dart' show FakeScreenAwake;

class FakeSteepAlert implements SteepAlert {
  var rings = 0;
  @override
  Future<void> ring() async => rings++;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;
  late FakeScreenAwake awake;
  late FakeSteepAlert alert;
  late ProviderContainer container;

  SteepTimer timer() => container.read(steepTimerProvider.notifier);
  SteepTimerState state() => container.read(steepTimerProvider);
  void run(Duration d) => now = now.add(d);

  setUp(() {
    now = DateTime(2026, 12, 3, 16);
    awake = FakeScreenAwake();
    alert = FakeSteepAlert();
    container = ProviderContainer(
      overrides: [
        nowProvider.overrideWithValue(() => now),
        screenAwakeProvider.overrideWithValue(awake),
        steepAlertProvider.overrideWithValue(alert),
      ],
    );
    addTearDown(container.dispose);
  });

  group('SteepTimerState', () {
    test('idle has no target and no time left', () {
      const s = SteepTimerState();
      expect(s.isIdle, isTrue);
      expect(s.isRunning, isFalse);
      expect(s.isStopped, isFalse);
      expect(s.alerted, isFalse);
      expect(s.elapsedAt(DateTime(2030)), Duration.zero);
      expect(s.remainingAt(DateTime(2030)), isNull);
    });

    test('running counts down from the target', () {
      final s = SteepTimerState(
        clock: ShotTimerState.running(DateTime(2026, 12, 3, 16)),
        targetS: 120,
      );
      final at = DateTime(2026, 12, 3, 16, 0, 30);
      expect(s.isRunning, isTrue);
      expect(s.elapsedAt(at), const Duration(seconds: 30));
      expect(s.remainingAt(at), const Duration(seconds: 90));
    });

    test('time left goes negative past the target', () {
      final s = SteepTimerState(
        clock: ShotTimerState.running(DateTime(2026, 12, 3, 16)),
        targetS: 60,
      );
      expect(
        s.remainingAt(DateTime(2026, 12, 3, 16, 1, 5)),
        const Duration(seconds: -5),
      );
    });

    test('stopped keeps its time whatever the clock says', () {
      const s = SteepTimerState(
        clock: ShotTimerState.stopped(Duration(seconds: 100)),
        targetS: 120,
      );
      expect(s.isStopped, isTrue);
      expect(s.remainingAt(DateTime(2099)), const Duration(seconds: 20));
    });
  });

  group('SteepTimer', () {
    test('starts idle', () {
      expect(state().isIdle, isTrue);
    });

    test('start runs from now with the target', () {
      timer().start(120);
      run(const Duration(seconds: 10));

      expect(state().isRunning, isTrue);
      expect(state().targetS, 120);
      expect(state().remainingAt(now), const Duration(seconds: 110));
    });

    test('start while running changes nothing', () {
      timer().start(120);
      run(const Duration(seconds: 10));
      timer().start(60);

      expect(state().targetS, 120);
      expect(state().elapsedAt(now), const Duration(seconds: 10));
      expect(awake.calls, ['on']);
    });

    test('rings once when the time is up', () {
      timer().start(60);
      run(const Duration(seconds: 59));
      timer().checkAlert();
      expect(alert.rings, 0, reason: 'not yet');

      run(const Duration(seconds: 1));
      timer().checkAlert();
      expect(alert.rings, 1);
      expect(state().alerted, isTrue);

      run(const Duration(seconds: 30));
      timer().checkAlert();
      expect(alert.rings, 1, reason: 'only once per steep');
      expect(state().isRunning, isTrue, reason: 'keeps counting');
    });

    test('a late check still rings', () {
      timer().start(60);
      run(const Duration(seconds: 75));
      timer().checkAlert();

      expect(alert.rings, 1);
    });

    test('checking while idle or stopped never rings', () {
      timer().checkAlert();
      timer().start(60);
      run(const Duration(seconds: 30));
      timer().stop();
      run(const Duration(seconds: 60));
      timer().checkAlert();

      expect(alert.rings, 0);
    });

    test('stop keeps the time, the target and whether it rang', () {
      timer().start(60);
      run(const Duration(seconds: 65));
      timer().checkAlert();
      timer().stop();
      run(const Duration(seconds: 30));

      expect(state().isStopped, isTrue);
      expect(state().elapsedAt(now), const Duration(seconds: 65));
      expect(state().targetS, 60);
      expect(state().alerted, isTrue);
    });

    test('stop when not running changes nothing', () {
      timer().stop();

      expect(state().isIdle, isTrue);
      expect(awake.calls, isEmpty);
    });

    test('start again after a stop is a new steep that rings again', () {
      timer().start(60);
      run(const Duration(seconds: 60));
      timer().checkAlert();
      timer().stop();

      timer().start(30);
      expect(state().alerted, isFalse);
      expect(state().elapsedAt(now), Duration.zero);
      run(const Duration(seconds: 30));
      timer().checkAlert();
      expect(alert.rings, 2);
    });

    test('reset goes back to idle from running or stopped', () {
      timer().start(60);
      timer().reset();
      expect(state().isIdle, isTrue);
      expect(state().targetS, isNull);

      timer().start(60);
      timer().stop();
      timer().reset();
      expect(state().isIdle, isTrue);
    });

    test('keeps the screen on only while running', () {
      timer().start(60);
      expect(awake.calls, ['on']);
      timer().stop();
      expect(awake.calls, ['on', 'off']);
      timer().reset();
      expect(awake.calls, ['on', 'off'], reason: 'already allowed to sleep');

      timer().start(60);
      timer().reset();
      expect(awake.calls, ['on', 'off', 'on', 'off']);
    });

    testWidgets('checks by itself while running', (tester) async {
      timer().start(1);
      run(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 250));

      expect(alert.rings, 1);
      timer().reset();
    });

    testWidgets('stops checking once stopped', (tester) async {
      timer().start(1);
      timer().stop();
      run(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));

      expect(alert.rings, 0);
    });
  });

  group('DeviceSteepAlert', () {
    test('vibrates and plays a sound', () async {
      final calls = <String>[];
      await DeviceSteepAlert(
        buzz: () async => calls.add('buzz'),
        chime: () async => calls.add('chime'),
      ).ring();

      expect(calls, unorderedEquals(['buzz', 'chime']));
    });

    test('a failing vibration still plays the sound', () async {
      final calls = <String>[];
      await DeviceSteepAlert(
        buzz: () async => throw PlatformException(code: 'no vibrator'),
        chime: () async => calls.add('chime'),
      ).ring();

      expect(calls, ['chime']);
    });

    test('a failing sound still vibrates', () async {
      final calls = <String>[];
      await DeviceSteepAlert(
        buzz: () async => calls.add('buzz'),
        chime: () => throw StateError('no player'),
      ).ring();

      expect(calls, ['buzz']);
    });

    test('vibrates in three 400 ms pulses', () {
      expect(steepAlertPattern, [0, 400, 200, 400, 200, 400]);
    });

    test('a missing plugin is ignored', () async {
      // No platform side in tests, so the real calls fail; ring must not.
      await expectLater(const DeviceSteepAlert().ring(), completes);
    });

    test('the chime asks the Android side to play', () async {
      final calls = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(chimeChannel, (call) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(chimeChannel, null));

      await playChime();

      expect(chimeChannel.name, 'brewshare/chime');
      expect(calls, ['play']);
    });

    test('a failing chime is ignored by the alert', () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        chimeChannel,
        (call) async => throw PlatformException(code: 'chime'),
      );
      addTearDown(() => messenger.setMockMethodCallHandler(chimeChannel, null));

      await expectLater(DeviceSteepAlert(buzz: () async {}).ring(), completes);
    });
  });

  test('the real alert is the device one', () {
    final real = ProviderContainer();
    addTearDown(real.dispose);
    expect(real.read(steepAlertProvider), isA<DeviceSteepAlert>());
  });
}
