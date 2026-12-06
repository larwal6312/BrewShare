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

/// Formats whole seconds as hours, for a brew that steeps for hours.
///
/// `43200` -> `12 h`, `66600` -> `18.5 h`, `1800` -> `0.5 h`.
String formatHours(int seconds) => '${formatNumber(seconds / 3600)} h';

/// Formats whole seconds as minutes and seconds, for brews that take minutes.
///
/// `190` -> `3:10`, `45` -> `0:45`, `600` -> `10:00`.
String formatMinutes(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}
