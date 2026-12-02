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
}
