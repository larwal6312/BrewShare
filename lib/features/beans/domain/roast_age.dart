/// Whole calendar days from [roastDate] to [now], or null when there is no
/// roast date or it is in the future.
///
/// Compares dates, not 24-hour spans, so 23:59 yesterday is 1 day and a
/// daylight-saving change can't shift the answer.
int? daysSinceRoast(DateTime? roastDate, DateTime now) {
  if (roastDate == null) return null;
  final roasted = DateTime.utc(roastDate.year, roastDate.month, roastDate.day);
  final today = DateTime.utc(now.year, now.month, now.day);
  final days = today.difference(roasted).inDays;
  return days < 0 ? null : days;
}

/// Text for the freshness line: "Roasted today", "Roasted yesterday" or
/// "12 days off roast".
String roastAgeLabel(int days) => switch (days) {
  0 => 'Roasted today',
  1 => 'Roasted yesterday',
  _ => '$days days off roast',
};
