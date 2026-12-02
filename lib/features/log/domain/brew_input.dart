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

/// Shot time in whole seconds, optional, 1 to 300.
String? validateShotTime(String? text) {
  if ((text ?? '').trim().isEmpty) return null;
  final v = parseWholeNumber(text);
  return v == null || v < 1 || v > 300 ? 'Use 1-300 s' : null;
}
