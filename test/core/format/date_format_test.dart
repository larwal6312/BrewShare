import 'package:brewshare/core/format/date_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('monthAbbreviations has 12 months starting in January', () {
    expect(monthAbbreviations, hasLength(12));
    expect(monthAbbreviations.first, 'Jan');
    expect(monthAbbreviations.last, 'Dec');
  });

  group('formatDateTime', () {
    test('formats a morning time', () {
      expect(
        formatDateTime(DateTime(2026, 12, 1, 9, 30)),
        'Dec 1, 2026 · 9:30 AM',
      );
    });

    test('formats an afternoon time', () {
      expect(
        formatDateTime(DateTime(2026, 11, 28, 15, 5)),
        'Nov 28, 2026 · 3:05 PM',
      );
    });

    test('midnight is 12:00 AM', () {
      expect(
        formatDateTime(DateTime(2026, 1, 2, 0, 0)),
        'Jan 2, 2026 · 12:00 AM',
      );
    });

    test('12:xx in the afternoon stays 12 PM', () {
      expect(
        formatDateTime(DateTime(2026, 1, 2, 12, 0)),
        'Jan 2, 2026 · 12:00 PM',
      );
      expect(
        formatDateTime(DateTime(2026, 1, 2, 12, 59)),
        'Jan 2, 2026 · 12:59 PM',
      );
    });

    test('last minute of the day', () {
      expect(
        formatDateTime(DateTime(2026, 12, 31, 23, 59)),
        'Dec 31, 2026 · 11:59 PM',
      );
    });

    test('pads minutes to two digits', () {
      expect(
        formatDateTime(DateTime(2026, 5, 3, 7, 4)),
        'May 3, 2026 · 7:04 AM',
      );
    });
  });

  group('formatDate', () {
    test('formats month, day and year', () {
      expect(formatDate(DateTime(2026, 12, 1)), 'Dec 1, 2026');
      expect(formatDate(DateTime(2026, 1, 31)), 'Jan 31, 2026');
    });

    test('ignores the time of day', () {
      expect(formatDate(DateTime(2026, 6, 5, 23, 59)), 'Jun 5, 2026');
    });
  });
}
