/// Formats a number with at most one decimal and no trailing `.0`.
///
/// `18` -> `18`, `18.5` -> `18.5`, `18.04` -> `18`.
String formatNumber(double value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// Formats a number for an edit box: every digit kept, no trailing `.0`.
///
/// Unlike [formatNumber] this never rounds, so editing a stored `37.25`
/// doesn't silently turn it into `37.3`. `18` -> `18`, `37.25` -> `37.25`.
String formatInput(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();
