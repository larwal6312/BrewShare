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

  group('validateWater', () {
    test('requires a value', () {
      expect(validateWater(null), 'Required');
      expect(validateWater(' '), 'Required');
    });

    test('accepts 1 to 2000 inclusive', () {
      for (final ok in ['1', '250', '250.5', '250,5', '2000']) {
        expect(validateWater(ok), isNull, reason: ok);
      }
    });

    test('rejects out of range and non-numbers', () {
      for (final bad in ['0', '0.5', '2000.1', '-250', 'lots']) {
        expect(validateWater(bad), 'Use 1-2000 g', reason: bad);
      }
    });
  });

  group('validateBloomWater', () {
    test('is optional', () {
      expect(validateBloomWater(null), isNull);
      expect(validateBloomWater(''), isNull);
    });

    test('accepts 1 to 500 inclusive', () {
      for (final ok in ['1', '45', '45.5', '500']) {
        expect(validateBloomWater(ok), isNull, reason: ok);
      }
    });

    test('rejects out of range and non-numbers', () {
      for (final bad in ['0', '500.1', 'x']) {
        expect(validateBloomWater(bad), 'Use 1-500 g', reason: bad);
      }
    });
  });

  group('validateBloomTime', () {
    test('is optional', () => expect(validateBloomTime(''), isNull));

    test('accepts whole seconds 1 to 300', () {
      for (final ok in ['1', '40', '300']) {
        expect(validateBloomTime(ok), isNull, reason: ok);
      }
    });

    test('rejects zero, too long, decimals and text', () {
      for (final bad in ['0', '301', '40.5', 'x']) {
        expect(validateBloomTime(bad), 'Use 1-300 s', reason: bad);
      }
    });
  });

  group('validatePours', () {
    test('is optional', () => expect(validatePours(null), isNull));

    test('accepts 1 to 20', () {
      for (final ok in ['1', '3', '20']) {
        expect(validatePours(ok), isNull, reason: ok);
      }
    });

    test('rejects zero, too many, decimals and text', () {
      for (final bad in ['0', '21', '2.5', 'x']) {
        expect(validatePours(bad), 'Use 1-20', reason: bad);
      }
    });
  });

  group('validateTotalTime', () {
    test('is optional', () => expect(validateTotalTime(' '), isNull));

    test('accepts whole seconds 1 to 1800', () {
      for (final ok in ['1', '190', '1800']) {
        expect(validateTotalTime(ok), isNull, reason: ok);
      }
    });

    test('rejects zero, over 30 minutes, decimals and text', () {
      for (final bad in ['0', '1801', '190.5', 'x']) {
        expect(validateTotalTime(bad), 'Use 1-1800 s', reason: bad);
      }
    });
  });
}
