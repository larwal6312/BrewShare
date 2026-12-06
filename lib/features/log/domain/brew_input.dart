/// Reads and checks the text a person types into the log form.
///
/// Each `validate...` returns an error message, or null when the text is fine.
/// Optional fields accept blank text.
library;

import '../../../core/input/input_parsing.dart';

String? _decimalInRange(
  String? text, {
  required double min,
  required double max,
  required String hint,
  required bool required,
}) {
  if ((text ?? '').trim().isEmpty) return required ? 'Required' : null;
  final v = parseDecimal(text);
  return v == null || v < min || v > max ? hint : null;
}

/// Dose in grams, required, 1 to 100.
String? validateDose(String? text) => _decimalInRange(
  text,
  min: 1,
  max: 100,
  hint: 'Use 1-100 g',
  required: true,
);

/// Yield in grams, required, 1 to 300.
String? validateYield(String? text) => _decimalInRange(
  text,
  min: 1,
  max: 300,
  hint: 'Use 1-300 g',
  required: true,
);

/// Water temperature in °C, optional, 50 to 100.
String? validateTemperature(String? text) => _decimalInRange(
  text,
  min: 50,
  max: 100,
  hint: 'Use 50-100',
  required: false,
);

String? _optionalWholeInRange(
  String? text, {
  required int min,
  required int max,
  required String hint,
}) {
  if ((text ?? '').trim().isEmpty) return null;
  final v = parseWholeNumber(text);
  return v == null || v < min || v > max ? hint : null;
}

/// Shot time in whole seconds, optional, 1 to 300.
String? validateShotTime(String? text) =>
    _optionalWholeInRange(text, min: 1, max: 300, hint: 'Use 1-300 s');

/// Pour-over water in grams, required, 1 to 2000.
String? validateWater(String? text) => _decimalInRange(
  text,
  min: 1,
  max: 2000,
  hint: 'Use 1-2000 g',
  required: true,
);

/// Pour-over bloom water in grams, optional, 1 to 500.
String? validateBloomWater(String? text) => _decimalInRange(
  text,
  min: 1,
  max: 500,
  hint: 'Use 1-500 g',
  required: false,
);

/// Pour-over bloom time in whole seconds, optional, 1 to 300.
String? validateBloomTime(String? text) =>
    _optionalWholeInRange(text, min: 1, max: 300, hint: 'Use 1-300 s');

/// Number of pours after the bloom, optional, 1 to 20.
String? validatePours(String? text) =>
    _optionalWholeInRange(text, min: 1, max: 20, hint: 'Use 1-20');

/// Pour-over total time in whole seconds, optional, 1 to 1800 (30 minutes).
String? validateTotalTime(String? text) =>
    _optionalWholeInRange(text, min: 1, max: 1800, hint: 'Use 1-1800 s');

/// Cold brew steep time in hours, optional, 0.5 to 72 (3 days).
String? validateSteepHours(String? text) => _decimalInRange(
  text,
  min: 0.5,
  max: 72,
  hint: 'Use 0.5-72 h',
  required: false,
);

/// Water or milk added to a cold brew concentrate in grams, optional, 1 to
/// 2000.
String? validateDilution(String? text) => _decimalInRange(
  text,
  min: 1,
  max: 2000,
  hint: 'Use 1-2000 g',
  required: false,
);

/// Tea leaf in grams, required, 0.5 to 50.
String? validateLeaf(String? text) => _decimalInRange(
  text,
  min: 0.5,
  max: 50,
  hint: 'Use 0.5-50 g',
  required: true,
);

/// Tea water in ml, required, 20 to 2000.
String? validateTeaWater(String? text) => _decimalInRange(
  text,
  min: 20,
  max: 2000,
  hint: 'Use 20-2000 ml',
  required: true,
);

/// Tea water temperature in °C, optional, 40 to 100. Lower than for coffee:
/// some green teas want water well under 70.
String? validateTeaTemperature(String? text) => _decimalInRange(
  text,
  min: 40,
  max: 100,
  hint: 'Use 40-100',
  required: false,
);

/// Steep time in whole seconds, optional, 1 to 1800 (30 minutes).
String? validateSteepTime(String? text) =>
    _optionalWholeInRange(text, min: 1, max: 1800, hint: 'Use 1-1800 s');
