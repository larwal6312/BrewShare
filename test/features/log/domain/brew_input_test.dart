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

  group('validateLeaf', () {
    test('is required', () {
      expect(validateLeaf(null), 'Required');
      expect(validateLeaf(' '), 'Required');
    });

    test('accepts 0.5 to 50 g, with a comma too', () {
      for (final ok in ['0.5', '2,5', '.5', '50']) {
        expect(validateLeaf(ok), isNull, reason: ok);
      }
    });

    test('rejects under 0.5, over 50 and text', () {
      for (final bad in ['0.4', '0', '50.1', 'x']) {
        expect(validateLeaf(bad), 'Use 0.5-50 g', reason: bad);
      }
    });
  });

  group('validateTeaWater', () {
    test('is required', () => expect(validateTeaWater(''), 'Required'));

    test('accepts 20 to 2000 ml', () {
      for (final ok in ['20', '250', '2000']) {
        expect(validateTeaWater(ok), isNull, reason: ok);
      }
    });

    test('rejects under 20, over 2000 and text', () {
      for (final bad in ['19.9', '2001', 'x']) {
        expect(validateTeaWater(bad), 'Use 20-2000 ml', reason: bad);
      }
    });
  });

  group('validateTeaTemperature', () {
    test('is optional', () => expect(validateTeaTemperature(''), isNull));

    test('accepts 40 to 100, cooler than coffee allows', () {
      for (final ok in ['40', '45', '70.5', '100']) {
        expect(validateTeaTemperature(ok), isNull, reason: ok);
      }
      expect(validateTemperature('45'), isNotNull, reason: 'coffee refuses');
    });

    test('rejects under 40, over 100 and text', () {
      for (final bad in ['39', '101', 'hot']) {
        expect(validateTeaTemperature(bad), 'Use 40-100', reason: bad);
      }
    });
  });

  group('validateSteepTime', () {
    test('is optional', () => expect(validateSteepTime(' '), isNull));

    test('accepts whole seconds 1 to 1800', () {
      for (final ok in ['1', '180', '1800']) {
        expect(validateSteepTime(ok), isNull, reason: ok);
      }
    });

    test('rejects zero, over 30 minutes, decimals and text', () {
      for (final bad in ['0', '1801', '90.5', 'x']) {
        expect(validateSteepTime(bad), 'Use 1-1800 s', reason: bad);
      }
    });
  });

  group('validateSteepHours', () {
    test('is optional', () => expect(validateSteepHours(' '), isNull));

    test('accepts 0.5 to 72 hours, with a comma too', () {
      for (final ok in ['0.5', '12', '18,5', '72']) {
        expect(validateSteepHours(ok), isNull, reason: ok);
      }
    });

    test('rejects under half an hour, over three days and text', () {
      for (final bad in ['0', '0.4', '72.5', 'x']) {
        expect(validateSteepHours(bad), 'Use 0.5-72 h', reason: bad);
      }
    });
  });

  group('validateDilution', () {
    test('is optional', () => expect(validateDilution(''), isNull));

    test('accepts 1 to 2000 g', () {
      for (final ok in ['1', '400', '2000']) {
        expect(validateDilution(ok), isNull, reason: ok);
      }
    });

    test('rejects zero, too much and text', () {
      for (final bad in ['0', '2001', 'x']) {
        expect(validateDilution(bad), 'Use 1-2000 g', reason: bad);
      }
    });
  });
}
