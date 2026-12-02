import 'brew.dart';
import 'brew_method.dart';

/// The method of the newest of [brews], or espresso when there are none.
///
/// The Log form starts on this method, so someone who makes the same kind of
/// coffee every day never has to pick it.
BrewMethod lastUsedMethod(Iterable<Brew> brews) {
  Brew? latest;
  for (final brew in brews) {
    if (latest == null || brew.brewedAt.isAfter(latest.brewedAt)) {
      latest = brew;
    }
  }
  return latest?.method ?? BrewMethod.espresso;
}
