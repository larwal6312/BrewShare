/// Checks the text typed into the tea form. Each function returns an error
/// message, or null when the text is fine.
library;

import '../../../core/input/input_parsing.dart';

const _maxText = 60;

/// The earliest harvest year accepted. Aged teas can be decades old.
const earliestHarvestYear = 1900;

/// Tea name: required, up to 60 characters.
String? validateTeaName(String? text) {
  final t = (text ?? '').trim();
  if (t.isEmpty) return 'Required';
  return t.length > _maxText ? 'Use $_maxText characters or fewer' : null;
}

/// Vendor or origin: optional, up to 60 characters.
String? validateTeaText(String? text) {
  final t = (text ?? '').trim();
  return t.length > _maxText ? 'Use $_maxText characters or fewer' : null;
}

/// Harvest year: optional, a whole year from [earliestHarvestYear] to
/// [thisYear] (a tea can't be picked in the future).
String? validateHarvestYear(String? text, {required int thisYear}) {
  if ((text ?? '').trim().isEmpty) return null;
  final v = parseWholeNumber(text);
  return v == null || v < earliestHarvestYear || v > thisYear
      ? 'Use $earliestHarvestYear-$thisYear'
      : null;
}
