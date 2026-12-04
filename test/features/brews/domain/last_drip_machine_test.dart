import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/last_drip_machine.dart';
import 'package:flutter_test/flutter_test.dart';

Brew _drip(String id, DateTime at, {String? machine}) => Brew(
  id: id,
  brewedAt: at,
  doseG: 30,
  details: DripDetails(waterG: 500, machine: machine),
);

Brew _pourOver(String id, DateTime at) => Brew(
  id: id,
  brewedAt: at,
  doseG: 15,
  details: const PourOverDetails(waterG: 250),
);

void main() {
  test('is null when there are no brews', () {
    expect(lastDripMachine(const []), isNull);
  });

  test('is null when no drip brew names a machine', () {
    expect(
      lastDripMachine([
        _pourOver('p', DateTime(2026, 12, 1)),
        _drip('d', DateTime(2026, 12, 2)),
      ]),
      isNull,
    );
  });

  test('is the machine of the only drip brew', () {
    expect(
      lastDripMachine([
        _drip('d', DateTime(2026, 12, 1), machine: 'Moccamaster'),
      ]),
      'Moccamaster',
    );
  });

  test('is the machine of the newest drip brew, whatever the list order', () {
    final older = _drip('old', DateTime(2026, 12, 1), machine: 'Bonavita');
    final newer = _drip('new', DateTime(2026, 12, 3), machine: 'Moccamaster');

    expect(lastDripMachine([older, newer]), 'Moccamaster');
    expect(lastDripMachine([newer, older]), 'Moccamaster');
  });

  test('skips newer drip brews that name no machine', () {
    expect(
      lastDripMachine([
        _drip('a', DateTime(2026, 12, 1), machine: 'Moccamaster'),
        _drip('b', DateTime(2026, 12, 2)),
      ]),
      'Moccamaster',
    );
  });

  test('ignores newer brews of other methods', () {
    expect(
      lastDripMachine([
        _drip('a', DateTime(2026, 12, 1), machine: 'Moccamaster'),
        _pourOver('b', DateTime(2026, 12, 2)),
      ]),
      'Moccamaster',
    );
  });
}
