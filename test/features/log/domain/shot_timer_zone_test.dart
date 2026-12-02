import 'package:brewshare/features/log/domain/shot_timer_zone.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('timerZone', () {
    test('below 25 s is under', () {
      expect(timerZone(Duration.zero), TimerZone.under);
      expect(
        timerZone(const Duration(seconds: 24, milliseconds: 999)),
        TimerZone.under,
      );
    });

    test('25 to 30 s is in range, both ends included', () {
      expect(timerZone(const Duration(seconds: 25)), TimerZone.inRange);
      expect(timerZone(const Duration(seconds: 28)), TimerZone.inRange);
      expect(timerZone(const Duration(seconds: 30)), TimerZone.inRange);
    });

    test('30.9 s still counts as 30 s', () {
      expect(
        timerZone(const Duration(seconds: 30, milliseconds: 900)),
        TimerZone.inRange,
      );
    });

    test('31 s and more is over', () {
      expect(timerZone(const Duration(seconds: 31)), TimerZone.over);
      expect(timerZone(const Duration(minutes: 5)), TimerZone.over);
    });
  });

  group('formatTimer', () {
    test('shows minutes and two-digit seconds', () {
      expect(formatTimer(Duration.zero), '0:00');
      expect(formatTimer(const Duration(seconds: 7)), '0:07');
      expect(
        formatTimer(const Duration(seconds: 28, milliseconds: 900)),
        '0:28',
      );
      expect(formatTimer(const Duration(seconds: 65)), '1:05');
      expect(formatTimer(const Duration(minutes: 12, seconds: 3)), '12:03');
    });

    test('never shows a negative time', () {
      expect(formatTimer(const Duration(seconds: -4)), '0:00');
    });
  });

  test('the target is 25 to 30 seconds', () {
    expect(targetShotSeconds.min, 25);
    expect(targetShotSeconds.max, 30);
  });
}
