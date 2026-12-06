import 'brew.dart';

/// The machine named on the newest of [brews] that is a drip brew with a
/// machine, or null when there is none.
///
/// The Log form fills the Machine field with it, so someone with one machine
/// at home types its name once.
String? lastDripMachine(Iterable<Brew> brews) {
  Brew? latest;
  for (final brew in brews) {
    if (brew.drip?.machine == null) continue;
    if (latest == null || brew.brewedAt.isAfter(latest.brewedAt)) {
      latest = brew;
    }
  }
  return latest?.drip?.machine;
}
