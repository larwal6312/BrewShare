import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/diary/domain/diary_section.dart';
import 'package:flutter_test/flutter_test.dart';

Brew _brew(String id, DateTime at) =>
    Brew(id: id, brewedAt: at, doseG: 18, details: EspressoDetails(yieldG: 36));

List<String> _ids(DiarySection s) => s.brews.map((b) => b.id).toList();

void main() {
  final now = DateTime(2026, 12, 1, 15);

  test('returns no sections for no brews', () {
    expect(groupBrewsByDay([], now), isEmpty);
  });

  test('labels today and yesterday', () {
    final sections = groupBrewsByDay([
      _brew('t', DateTime(2026, 12, 1, 8)),
      _brew('y', DateTime(2026, 11, 30, 20)),
    ], now);

    expect(sections.map((s) => s.label), ['Today', 'Yesterday']);
  });

  test('labels older days with month and day', () {
    final sections = groupBrewsByDay([
      _brew('a', DateTime(2026, 11, 28, 8)),
    ], now);
    expect(sections.single.label, 'Nov 28');
  });

  test('adds the year for days in other years', () {
    final sections = groupBrewsByDay([
      _brew('a', DateTime(2025, 12, 31, 8)),
    ], now);
    expect(sections.single.label, 'Dec 31, 2025');
  });

  test('groups brews of the same day together, newest first', () {
    final sections = groupBrewsByDay([
      _brew('early', DateTime(2026, 12, 1, 7)),
      _brew('late', DateTime(2026, 12, 1, 13)),
      _brew('mid', DateTime(2026, 12, 1, 10)),
    ], now);

    expect(sections, hasLength(1));
    expect(_ids(sections.single), ['late', 'mid', 'early']);
  });

  test('sorts unsorted input and orders days newest first', () {
    final sections = groupBrewsByDay([
      _brew('old', DateTime(2026, 11, 20, 8)),
      _brew('today', DateTime(2026, 12, 1, 8)),
      _brew('yest', DateTime(2026, 11, 30, 8)),
      _brew('today2', DateTime(2026, 12, 1, 9)),
    ], now);

    expect(sections.map((s) => s.label), ['Today', 'Yesterday', 'Nov 20']);
    expect(_ids(sections.first), ['today2', 'today']);
  });

  test('uses calendar days, not 24 hours: 23:59 yesterday is Yesterday', () {
    final early = DateTime(2026, 12, 1, 0, 5);
    final sections = groupBrewsByDay([
      _brew('a', DateTime(2026, 11, 30, 23, 59)),
    ], early);

    expect(sections.single.label, 'Yesterday');
  });

  test('00:00 today is Today', () {
    final sections = groupBrewsByDay([_brew('a', DateTime(2026, 12, 1))], now);
    expect(sections.single.label, 'Today');
  });

  test('yesterday works across a month boundary', () {
    final firstOfMonth = DateTime(2026, 12, 1, 9);
    final sections = groupBrewsByDay([
      _brew('a', DateTime(2026, 11, 30, 9)),
    ], firstOfMonth);
    expect(sections.single.label, 'Yesterday');
  });

  test('yesterday works across a year boundary', () {
    final newYear = DateTime(2027, 1, 1, 9);
    final sections = groupBrewsByDay([
      _brew('a', DateTime(2026, 12, 31, 9)),
    ], newYear);
    expect(sections.single.label, 'Yesterday');
  });

  test('a brew dated in the future gets its own date label', () {
    final sections = groupBrewsByDay([
      _brew('f', DateTime(2026, 12, 5, 9)),
    ], now);
    expect(sections.single.label, 'Dec 5');
  });

  test('does not modify the input list', () {
    final input = [
      _brew('a', DateTime(2026, 11, 1)),
      _brew('b', DateTime(2026, 12, 1)),
    ];
    groupBrewsByDay(input, now);
    expect(input.map((b) => b.id), ['a', 'b']);
  });
}
