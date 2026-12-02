import 'package:brewshare/features/beans/domain/roast_age.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 1, 15, 30);

  group('daysSinceRoast', () {
    test('is null without a roast date', () {
      expect(daysSinceRoast(null, now), isNull);
    });

    test('is 0 for today, whatever the time', () {
      expect(daysSinceRoast(DateTime(2026, 12, 1), now), 0);
      expect(daysSinceRoast(DateTime(2026, 12, 1, 23, 59), now), 0);
    });

    test('counts whole calendar days', () {
      expect(daysSinceRoast(DateTime(2026, 11, 30), now), 1);
      expect(daysSinceRoast(DateTime(2026, 11, 21), now), 10);
      expect(daysSinceRoast(DateTime(2026, 11, 1), now), 30);
    });

    test('uses dates, not 24 hours: 23:59 yesterday is 1 day', () {
      final earlyMorning = DateTime(2026, 12, 1, 0, 5);
      expect(daysSinceRoast(DateTime(2026, 11, 30, 23, 59), earlyMorning), 1);
    });

    test('works across month and year boundaries', () {
      expect(daysSinceRoast(DateTime(2026, 12, 28), DateTime(2027, 1, 2)), 5);
      expect(daysSinceRoast(DateTime(2026, 2, 28), DateTime(2026, 3, 1)), 1);
    });

    test('counts the leap day', () {
      expect(daysSinceRoast(DateTime(2028, 2, 28), DateTime(2028, 3, 1)), 2);
    });

    test('is not thrown off by daylight saving changes', () {
      // 3 calendar days, though one of the days is 23 or 25 hours long.
      expect(daysSinceRoast(DateTime(2026, 3, 7), DateTime(2026, 3, 10)), 3);
      expect(daysSinceRoast(DateTime(2026, 10, 30), DateTime(2026, 11, 2)), 3);
    });

    test('is null for a date in the future', () {
      expect(daysSinceRoast(DateTime(2026, 12, 2), now), isNull);
    });

    test('is 0 for a roast date later today', () {
      expect(daysSinceRoast(DateTime(2026, 12, 1, 23), now), 0);
    });
  });

  group('roastAgeLabel', () {
    test('today and yesterday read naturally', () {
      expect(roastAgeLabel(0), 'Roasted today');
      expect(roastAgeLabel(1), 'Roasted yesterday');
    });

    test('other days say how many', () {
      expect(roastAgeLabel(2), '2 days off roast');
      expect(roastAgeLabel(14), '14 days off roast');
      expect(roastAgeLabel(100), '100 days off roast');
    });
  });
}
