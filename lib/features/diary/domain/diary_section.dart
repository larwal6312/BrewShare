import '../../../core/format/date_format.dart';
import '../../brews/domain/espresso_brew.dart';

/// Brews pulled on one calendar day, under a heading like "Today".
class DiarySection {
  const DiarySection({required this.label, required this.brews});

  final String label;
  final List<EspressoBrew> brews;
}

/// Groups [brews] by calendar day, newest day first, newest brew first within
/// a day. Days are compared by date, not by 24-hour distance, so midnight and
/// daylight-saving changes behave.
///
/// Labels are "Today", "Yesterday", then "Nov 28" (with the year when it
/// isn't the current year).
List<DiarySection> groupBrewsByDay(List<EspressoBrew> brews, DateTime now) {
  final sorted = [...brews]..sort((a, b) => b.brewedAt.compareTo(a.brewedAt));
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = DateTime(now.year, now.month, now.day - 1);

  final sections = <DiarySection>[];
  DateTime? currentDay;
  var current = <EspressoBrew>[];

  void close() {
    final day = currentDay;
    if (day != null) {
      sections.add(
        DiarySection(label: _label(day, today, yesterday), brews: current),
      );
    }
  }

  for (final brew in sorted) {
    final at = brew.brewedAt;
    final day = DateTime(at.year, at.month, at.day);
    if (day != currentDay) {
      close();
      currentDay = day;
      current = [];
    }
    current.add(brew);
  }
  close();
  return sections;
}

String _label(DateTime day, DateTime today, DateTime yesterday) {
  if (day == today) return 'Today';
  if (day == yesterday) return 'Yesterday';
  final text = '${monthAbbreviations[day.month - 1]} ${day.day}';
  return day.year == today.year ? text : '$text, ${day.year}';
}
