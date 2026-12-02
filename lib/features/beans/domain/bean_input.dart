/// Checks the text typed into the add-bean form. Each function returns an
/// error message, or null when the text is fine.
library;

import '../../../core/input/input_parsing.dart';

const _maxText = 60;

/// Bean name: required, up to 60 characters.
String? validateBeanName(String? text) {
  final t = (text ?? '').trim();
  if (t.isEmpty) return 'Required';
  return t.length > _maxText ? 'Use $_maxText characters or fewer' : null;
}

/// Roaster or origin: optional, up to 60 characters.
String? validateBeanText(String? text) {
  final t = (text ?? '').trim();
  return t.length > _maxText ? 'Use $_maxText characters or fewer' : null;
}

/// Bag size in grams: optional, 1 to 5000.
String? validateBagSize(String? text) {
  if ((text ?? '').trim().isEmpty) return null;
  final v = parseDecimal(text);
  return v == null || v < 1 || v > 5000 ? 'Use 1-5000 g' : null;
}
