/// Short month names, January first.
const monthAbbreviations = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
];

/// Date like `Dec 1, 2026`.
String formatDate(DateTime at) =>
    '${monthAbbreviations[at.month - 1]} ${at.day}, ${at.year}';

/// Date and 12-hour time like `Dec 1, 2026 · 9:30 AM`.
String formatDateTime(DateTime at) {
  final hour12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
  final minute = at.minute.toString().padLeft(2, '0');
  final period = at.hour < 12 ? 'AM' : 'PM';
  return '${formatDate(at)} · $hour12:$minute $period';
}
