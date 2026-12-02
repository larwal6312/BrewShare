import 'package:brewshare/core/input/input_parsing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseDecimal', () {
    test('parses whole and decimal numbers', () {
      expect(parseDecimal('18'), 18);
      expect(parseDecimal('18.5'), 18.5);
      expect(parseDecimal('.5'), 0.5);
      expect(parseDecimal('18.'), 18);
    });

    test('accepts a comma as the decimal mark', () {
      expect(parseDecimal('18,5'), 18.5);
    });

    test('ignores surrounding spaces', () {
      expect(parseDecimal('  18.5 '), 18.5);
    });

    test('returns null for blank or null', () {
      expect(parseDecimal(null), isNull);
      expect(parseDecimal(''), isNull);
      expect(parseDecimal('   '), isNull);
    });

    test('returns null for non-numbers', () {
      for (final bad in [
        'abc',
        '1.2.3',
        '-5',
        '1e5',
        'NaN',
        'Infinity',
        '18g',
        '.',
      ]) {
        expect(parseDecimal(bad), isNull, reason: bad);
      }
    });
  });

  group('parseWholeNumber', () {
    test('parses digits', () {
      expect(parseWholeNumber('28'), 28);
      expect(parseWholeNumber(' 28 '), 28);
      expect(parseWholeNumber('0'), 0);
    });

    test('returns null for blank, decimals, negatives and text', () {
      for (final bad in [null, '', ' ', '2.5', '-3', 'ab', '1e2']) {
        expect(parseWholeNumber(bad), isNull, reason: '$bad');
      }
    });
  });

  group('trimmedOrNull', () {
    test('trims text', () => expect(trimmedOrNull('  14 '), '14'));
    test('blank becomes null', () {
      expect(trimmedOrNull(''), isNull);
      expect(trimmedOrNull('   '), isNull);
      expect(trimmedOrNull(null), isNull);
    });
  });
}
