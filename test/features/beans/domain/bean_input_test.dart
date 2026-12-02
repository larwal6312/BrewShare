import 'package:brewshare/features/beans/domain/bean_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateBeanName', () {
    test('is required', () {
      expect(validateBeanName(null), 'Required');
      expect(validateBeanName(''), 'Required');
      expect(validateBeanName('   '), 'Required');
    });

    test('accepts ordinary names', () {
      expect(validateBeanName('Guji Natural'), isNull);
      expect(validateBeanName('A'), isNull);
    });

    test('allows exactly 60 characters but not 61', () {
      expect(validateBeanName('a' * 60), isNull);
      expect(validateBeanName('a' * 61), 'Use 60 characters or fewer');
    });

    test('ignores surrounding spaces when counting', () {
      expect(validateBeanName('  ${'a' * 60}  '), isNull);
    });
  });

  group('validateBeanText', () {
    test('is optional', () {
      expect(validateBeanText(null), isNull);
      expect(validateBeanText(''), isNull);
      expect(validateBeanText('   '), isNull);
    });

    test('allows up to 60 characters', () {
      expect(validateBeanText('Onyx'), isNull);
      expect(validateBeanText('a' * 60), isNull);
      expect(validateBeanText('a' * 61), 'Use 60 characters or fewer');
    });
  });

  group('validateBagSize', () {
    test('is optional', () {
      expect(validateBagSize(null), isNull);
      expect(validateBagSize(''), isNull);
      expect(validateBagSize('  '), isNull);
    });

    test('accepts 1 to 5000 inclusive', () {
      for (final ok in ['1', '250', '340.5', '2270', '5000', '250,5']) {
        expect(validateBagSize(ok), isNull, reason: ok);
      }
    });

    test('rejects out of range and non-numbers', () {
      for (final bad in ['0', '0.9', '5000.1', '99999', 'abc', '-5']) {
        expect(validateBagSize(bad), 'Use 1-5000 g', reason: bad);
      }
    });
  });
}
