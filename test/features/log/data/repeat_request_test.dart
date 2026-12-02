import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/log/data/repeat_request.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final shot = Brew(
    id: 'a',
    brewedAt: DateTime(2026, 12, 1),
    doseG: 18,
    details: EspressoDetails(yieldG: 36),
  );

  test('starts with nothing waiting', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(repeatRequestProvider), isNull);
  });

  test('request holds the shot until it is cleared', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(repeatRequestProvider.notifier).request(shot);
    expect(container.read(repeatRequestProvider), shot);

    container.read(repeatRequestProvider.notifier).clear();
    expect(container.read(repeatRequestProvider), isNull);
  });

  test('asking again for the same shot is announced again', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final seen = <Brew?>[];
    container.listen(repeatRequestProvider, (_, v) => seen.add(v));
    final notifier = container.read(repeatRequestProvider.notifier);

    notifier
      ..request(shot)
      ..clear()
      ..request(shot);

    expect(seen, [shot, null, shot]);
  });
}
