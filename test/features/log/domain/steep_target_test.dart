import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/log/domain/steep_target.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('usualSteepSeconds', () {
    test('has a usual time for every type', () {
      expect(usualSteepSeconds(TeaType.green), 120);
      expect(usualSteepSeconds(TeaType.white), 240);
      expect(usualSteepSeconds(TeaType.oolong), 180);
      expect(usualSteepSeconds(TeaType.black), 180);
      expect(usualSteepSeconds(TeaType.puerh), 240);
      expect(usualSteepSeconds(TeaType.herbal), 300);
    });

    test('an unknown type gets the default 3 minutes', () {
      expect(usualSteepSeconds(null), defaultSteepSeconds);
      expect(defaultSteepSeconds, 180);
    });

    test('every usual time is a valid steep time', () {
      for (final type in [...TeaType.values, null]) {
        final s = usualSteepSeconds(type);
        expect(s, inInclusiveRange(1, 1800), reason: '$type');
      }
    });
  });

  group('steepTarget', () {
    test('uses what was entered', () {
      expect(steepTarget(90, TeaType.green), 90);
      expect(steepTarget(90, null), 90);
    });

    test('takes the edges of the valid range', () {
      expect(steepTarget(1, TeaType.green), 1);
      expect(steepTarget(1800, TeaType.green), 1800);
    });

    test('nothing entered falls back to the usual time for the type', () {
      expect(steepTarget(null, TeaType.green), 120);
      expect(steepTarget(null, TeaType.herbal), 300);
      expect(steepTarget(null, null), 180);
    });

    test('an invalid time falls back too', () {
      expect(steepTarget(0, TeaType.green), 120);
      expect(steepTarget(-5, TeaType.green), 120);
      expect(steepTarget(1801, TeaType.green), 120);
    });
  });

  group('formatCountdown', () {
    test('shows the full time at the start', () {
      expect(formatCountdown(const Duration(seconds: 180)), '3:00');
    });

    test('rounds a part second up', () {
      expect(formatCountdown(const Duration(milliseconds: 179800)), '3:00');
      expect(formatCountdown(const Duration(milliseconds: 179000)), '2:59');
      expect(formatCountdown(const Duration(milliseconds: 1)), '0:01');
    });

    test('reads 0:00 exactly when the time is up', () {
      expect(formatCountdown(Duration.zero), '0:00');
    });

    test('the first second over still reads 0:00', () {
      expect(formatCountdown(const Duration(milliseconds: -999)), '0:00');
    });

    test('past the target counts up with a plus', () {
      expect(formatCountdown(const Duration(seconds: -1)), '+0:01');
      expect(formatCountdown(const Duration(milliseconds: -5500)), '+0:05');
      expect(formatCountdown(const Duration(seconds: -75)), '+1:15');
    });
  });

  group('usualBrewSeconds', () {
    test('French press is 4 minutes and AeroPress 2', () {
      expect(usualBrewSeconds(BrewMethod.frenchPress), 240);
      expect(usualBrewSeconds(BrewMethod.aeroPress), 120);
    });

    test('a method that is not steeped has no usual time', () {
      for (final m in [
        BrewMethod.espresso,
        BrewMethod.pourOver,
        BrewMethod.drip,
        BrewMethod.tea,
        BrewMethod.gongfu,
      ]) {
        expect(usualBrewSeconds(m), isNull, reason: m.name);
      }
    });
  });

  group('brewTarget', () {
    test('uses what was entered when it is a valid time', () {
      expect(brewTarget(90, BrewMethod.frenchPress), 90);
      expect(brewTarget(1, BrewMethod.aeroPress), 1);
      expect(brewTarget(1800, BrewMethod.aeroPress), 1800);
    });

    test('falls back to the usual time when nothing valid was entered', () {
      expect(brewTarget(null, BrewMethod.frenchPress), 240);
      expect(brewTarget(0, BrewMethod.frenchPress), 240);
      expect(brewTarget(1801, BrewMethod.aeroPress), 120);
    });

    test('is null for a method with no usual time and nothing entered', () {
      expect(brewTarget(null, BrewMethod.drip), isNull);
    });
  });
}
