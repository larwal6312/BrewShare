import 'package:brewshare/features/log/domain/pour_over_phase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pourOverPhase', () {
    test('is bloom from the start until the bloom time', () {
      expect(pourOverPhase(Duration.zero, 45), PourOverPhase.bloom);
      expect(
        pourOverPhase(const Duration(seconds: 44), 45),
        PourOverPhase.bloom,
      );
    });

    test('counts whole seconds: 44.9 s is still blooming', () {
      expect(
        pourOverPhase(const Duration(milliseconds: 44900), 45),
        PourOverPhase.bloom,
      );
    });

    test('is pouring from the bloom time on', () {
      expect(
        pourOverPhase(const Duration(seconds: 45), 45),
        PourOverPhase.pouring,
      );
      expect(
        pourOverPhase(const Duration(minutes: 3), 45),
        PourOverPhase.pouring,
      );
    });

    test('follows the bloom time given', () {
      expect(
        pourOverPhase(const Duration(seconds: 50), 60),
        PourOverPhase.bloom,
      );
      expect(
        pourOverPhase(const Duration(seconds: 30), 30),
        PourOverPhase.pouring,
      );
    });
  });

  group('bloomTarget', () {
    test('is 45 s when nothing is entered', () {
      expect(bloomTarget(null), 45);
      expect(defaultBloomSeconds, 45);
    });

    test('is what was entered when sensible', () {
      expect(bloomTarget(1), 1);
      expect(bloomTarget(40), 40);
      expect(bloomTarget(300), 300);
    });

    test('falls back to 45 s for a value the form would refuse', () {
      expect(bloomTarget(0), 45);
      expect(bloomTarget(-5), 45);
      expect(bloomTarget(301), 45);
    });
  });
}
