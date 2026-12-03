import 'package:brewshare/features/teas/domain/tea_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateTeaName', () {
    test('is required', () {
      expect(validateTeaName(null), 'Required');
      expect(validateTeaName(''), 'Required');
      expect(validateTeaName('   '), 'Required');
    });

    test('accepts ordinary names', () {
      expect(validateTeaName('Da Hong Pao'), isNull);
      expect(validateTeaName('A'), isNull);
    });

    test('allows exactly 60 characters but not 61', () {
      expect(validateTeaName('a' * 60), isNull);
      expect(validateTeaName('a' * 61), 'Use 60 characters or fewer');
    });

    test('ignores surrounding spaces when counting', () {
      expect(validateTeaName('  ${'a' * 60}  '), isNull);
    });
  });

  group('validateTeaText', () {
    test('is optional', () {
      expect(validateTeaText(null), isNull);
      expect(validateTeaText(''), isNull);
      expect(validateTeaText('  '), isNull);
    });

    test('allows exactly 60 characters but not 61', () {
      expect(validateTeaText('a' * 60), isNull);
      expect(validateTeaText('a' * 61), 'Use 60 characters or fewer');
    });

    test('ignores surrounding spaces when counting', () {
      expect(validateTeaText(' ${'a' * 60} '), isNull);
    });
  });

  group('validateHarvestYear', () {
    String? check(String? text) => validateHarvestYear(text, thisYear: 2026);

    test('is optional', () {
      expect(check(null), isNull);
      expect(check(''), isNull);
      expect(check('  '), isNull);
    });

    test('accepts the earliest year and this year', () {
      expect(earliestHarvestYear, 1900);
      expect(check('1900'), isNull);
      expect(check('2026'), isNull);
      expect(check(' 2020 '), isNull);
    });

    test('refuses years before 1900', () {
      expect(check('1899'), 'Use 1900-2026');
      expect(check('0'), 'Use 1900-2026');
    });

    test('refuses years in the future', () {
      expect(check('2027'), 'Use 1900-2026');
    });

    test('follows the given current year', () {
      expect(validateHarvestYear('2027', thisYear: 2027), isNull);
      expect(validateHarvestYear('2027', thisYear: 2026), isNotNull);
    });

    test('refuses anything that is not a whole year', () {
      expect(check('2020.5'), 'Use 1900-2026');
      expect(check('-2020'), 'Use 1900-2026');
      expect(check('twenty'), 'Use 1900-2026');
      expect(check('20 20'), 'Use 1900-2026');
    });
  });
}
