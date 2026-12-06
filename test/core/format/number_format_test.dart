import 'package:brewshare/core/format/number_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatNumber', () {
    test('drops a trailing .0', () {
      expect(formatNumber(18), '18');
      expect(formatNumber(36.0), '36');
    });

    test('keeps one decimal when needed', () {
      expect(formatNumber(18.5), '18.5');
      expect(formatNumber(93.5), '93.5');
    });

    test('rounds to one decimal', () {
      expect(formatNumber(18.04), '18');
      expect(formatNumber(18.26), '18.3');
    });

    test('handles zero and negatives', () {
      expect(formatNumber(0), '0');
      expect(formatNumber(-2.5), '-2.5');
    });
  });

  group('formatInput', () {
    test('drops a trailing .0', () {
      expect(formatInput(18), '18');
      expect(formatInput(100), '100');
      expect(formatInput(0), '0');
    });

    test('keeps every decimal digit', () {
      expect(formatInput(37.25), '37.25');
      expect(formatInput(18.5), '18.5');
      expect(formatInput(0.1), '0.1');
    });

    test('round-trips through the form parser', () {
      for (final v in [18.0, 18.5, 37.25, 93.75, 0.5]) {
        expect(double.parse(formatInput(v)), v);
      }
    });
  });

  group('formatMinutes', () {
    test('shows minutes and two-digit seconds', () {
      expect(formatMinutes(190), '3:10');
      expect(formatMinutes(605), '10:05');
    });

    test('under a minute starts with 0', () {
      expect(formatMinutes(45), '0:45');
      expect(formatMinutes(0), '0:00');
    });

    test('whole minutes end in :00', () {
      expect(formatMinutes(60), '1:00');
      expect(formatMinutes(1800), '30:00');
    });
  });

  group('formatHours', () {
    test('whole hours have no decimal', () {
      expect(formatHours(43200), '12 h');
      expect(formatHours(86400), '24 h');
    });

    test('part hours show one decimal', () {
      expect(formatHours(66600), '18.5 h');
      expect(formatHours(1800), '0.5 h');
    });
  });
}
