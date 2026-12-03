import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/domain/last_used_method.dart';
import 'package:flutter_test/flutter_test.dart';

Brew _brew(String id, DateTime at, BrewDetails details) =>
    Brew(id: id, brewedAt: at, doseG: 15, details: details);

const _espresso = EspressoDetails(yieldG: 36);
const _pourOver = PourOverDetails(waterG: 250);

void main() {
  test('is espresso when there are no brews', () {
    expect(lastUsedMethod(const []), BrewMethod.espresso);
  });

  test('is the method of the only brew', () {
    expect(
      lastUsedMethod([_brew('a', DateTime(2026, 12, 1), _pourOver)]),
      BrewMethod.pourOver,
    );
  });

  test('is the method of the newest brew, whatever the list order', () {
    final older = _brew('old', DateTime(2026, 12, 1, 7), _espresso);
    final newer = _brew('new', DateTime(2026, 12, 1, 9), _pourOver);

    expect(lastUsedMethod([older, newer]), BrewMethod.pourOver);
    expect(lastUsedMethod([newer, older]), BrewMethod.pourOver);
  });

  test('goes back to espresso when the newest brew is a shot', () {
    expect(
      lastUsedMethod([
        _brew('a', DateTime(2026, 12, 1, 7), _pourOver),
        _brew('b', DateTime(2026, 12, 1, 8), _pourOver),
        _brew('c', DateTime(2026, 12, 1, 9), _espresso),
      ]),
      BrewMethod.espresso,
    );
  });

  test('is tea when the newest brew is a tea', () {
    expect(
      lastUsedMethod([
        _brew('a', DateTime(2026, 12, 1, 7), _espresso),
        _brew('b', DateTime(2026, 12, 1, 9), const TeaDetails(waterG: 250)),
      ]),
      BrewMethod.tea,
    );
  });

  test('a tie keeps the first one listed', () {
    final at = DateTime(2026, 12, 1, 8);
    expect(
      lastUsedMethod([_brew('a', at, _pourOver), _brew('b', at, _espresso)]),
      BrewMethod.pourOver,
    );
  });
}
