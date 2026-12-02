/// Reads the text a person types into a form field.
library;

final _decimal = RegExp(r'^(\d+\.?\d*|\.\d+)$');
final _whole = RegExp(r'^\d+$');

/// Parses a decimal like `18`, `18.5`, `.5` or `18,5` (comma allowed).
/// Returns null for blank or anything else, including `NaN` and `1e5`.
double? parseDecimal(String? text) {
  final t = (text ?? '').trim().replaceAll(',', '.');
  if (!_decimal.hasMatch(t)) return null;
  return double.tryParse(t);
}

/// Parses a whole number like `28`. Returns null for blank or anything else.
int? parseWholeNumber(String? text) {
  final t = (text ?? '').trim();
  if (!_whole.hasMatch(t)) return null;
  return int.tryParse(t);
}

/// Trims [text]; returns null if nothing is left.
String? trimmedOrNull(String? text) {
  final t = text?.trim() ?? '';
  return t.isEmpty ? null : t;
}
