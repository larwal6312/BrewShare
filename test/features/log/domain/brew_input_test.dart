import 'package:brewshare/features/log/domain/brew_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateDose', () {
    test('requires a value', () {
      expect(validateDose(null), 'Required');
      expect(validateDose(''), 'Required');
      expect(validateDose('  '), 'Required');
    });

    test('accepts 1 to 100 inclusive', () {
      for (final ok in ['1', '18', '18.5', '100', '18,5']) {
        expect(validateDose(ok), isNull, reason: ok);
      }
    });

    test('rejects out of range and non-numbers', () {
      for (final bad in ['0', '0.9', '100.1', '500', 'abc', '-5']) {
        expect(validateDose(bad), 'Use 1-100 g', reason: bad);
      }
    });
  });

  group('validateYield', () {
    test('requires a value', () => expect(validateYield(''), 'Required'));

    test('accepts 1 to 300 inclusive', () {
      for (final ok in ['1', '36', '300']) {
        expect(validateYield(ok), isNull, reason: ok);
      }
    });

    test('rejects out of range and non-numbers', () {
      for (final bad in ['0', '300.1', 'x']) {
        expect(validateYield(bad), 'Use 1-300 g', reason: bad);
      }
    });
  });

  group('validateTemperature', () {
    test('is optional', () {
      expect(validateTemperature(null), isNull);
      expect(validateTemperature(''), isNull);
    });

    test('accepts 50 to 100 inclusive', () {
      for (final ok in ['50', '93', '93.5', '100']) {
        expect(validateTemperature(ok), isNull, reason: ok);
      }
    });

    test('rejects out of range and non-numbers', () {
      for (final bad in ['49.9', '100.1', '200', 'hot']) {
        expect(validateTemperature(bad), 'Use 50-100', reason: bad);
      }
    });
  });

  group('validateShotTime', () {
    test('is optional', () {
      expect(validateShotTime(null), isNull);
      expect(validateShotTime(' '), isNull);
    });

    test('accepts whole seconds 1 to 300', () {
      for (final ok in ['1', '28', '300']) {
        expect(validateShotTime(ok), isNull, reason: ok);
      }
    });

    test('rejects zero, too long, decimals and text', () {
      for (final bad in ['0', '301', '28.5', 'x']) {
        expect(validateShotTime(bad), 'Use 1-300 s', reason: bad);
      }
    });
  });
}
