import '../../brews/domain/bag_share.dart';
import '../../brews/domain/espresso_brew.dart';
import 'bag.dart';

/// How long a used-up bag stays in the list before it is removed.
const usedUpBagRetention = Duration(days: 30);

/// Grams used up from each bag by [brews], keyed by bag id.
///
/// Pass only live (not deleted) brews. A shot counts for every bag it took
/// grams from. This is how "amount left" stays right when a shot is edited,
/// deleted or restored: it is never stored, only worked out from the shots
/// that exist.
Map<String, double> gramsUsedByBag(Iterable<EspressoBrew> brews) {
  final used = <String, double>{};
  for (final brew in brews) {
    for (final share in brew.bagShares) {
      used[share.bagId] = (used[share.bagId] ?? 0) + share.grams;
    }
  }
  return used;
}

/// [bags] from the oldest to the newest, by roast date (or the day added if
/// the roast date is unknown). Ties go to the one added first.
List<Bag> oldestFirst(Iterable<Bag> bags) {
  final sorted = [...bags];
  sorted.sort((a, b) {
    final byAge = a.ageDate.compareTo(b.ageDate);
    if (byAge != 0) return byAge;
    final byAdded = a.addedAt.compareTo(b.addedAt);
    return byAdded != 0 ? byAdded : a.id.compareTo(b.id);
  });
  return sorted;
}

/// The bag being used right now: the oldest one that still has beans left, or
/// null when there are no bags or every bag is used up.
///
/// [usedByBag] is what [gramsUsedByBag] gives.
Bag? currentBag(Iterable<Bag> bags, Map<String, double> usedByBag) {
  for (final bag in oldestFirst(bags)) {
    if (bag.hasBeansLeft(usedByBag[bag.id] ?? 0)) return bag;
  }
  return null;
}

/// Splits a shot's [doseG] across [bags], oldest first.
///
/// It takes what is left of the oldest bag with beans left, then carries on
/// with the next, until the dose is covered. A bag of unknown size takes
/// whatever is still needed. If every bag runs out first, the rest of the
/// dose is not counted against any bag.
///
/// [usedByBag] is what the *other* shots have already used (leave this shot's
/// own earlier shares out when working out an edit).
List<BagShare> allocateDose(
  double doseG,
  Iterable<Bag> bags,
  Map<String, double> usedByBag,
) {
  final shares = <BagShare>[];
  var remaining = doseG;
  for (final bag in oldestFirst(bags)) {
    if (remaining <= 0) break;
    final used = usedByBag[bag.id] ?? 0;
    if (!bag.hasBeansLeft(used)) continue;
    final left = bag.leftG(used); // null: size unknown, takes everything
    final take = left == null || left > remaining ? remaining : left;
    if (take > 0) {
      shares.add(BagShare(bagId: bag.id, grams: take));
      remaining -= take;
    }
  }
  return shares;
}

/// The day the last shot took coffee from [bag], or the day the bag was added
/// if no shot has.
DateTime lastUsedOn(Bag bag, Iterable<EspressoBrew> brews) {
  DateTime? latest;
  for (final brew in brews) {
    if (!brew.bagShares.any((s) => s.bagId == bag.id)) continue;
    if (latest == null || brew.brewedAt.isAfter(latest)) latest = brew.brewedAt;
  }
  final at = latest ?? bag.addedAt;
  return DateTime(at.year, at.month, at.day);
}

/// The day a used-up bag is taken out of the list: [retention] after the last
/// shot that used it. Null if the bag still has beans left (or its size is
/// unknown, so it can never be used up).
DateTime? removalDate(
  Bag bag,
  double usedG,
  Iterable<EspressoBrew> brews, {
  Duration retention = usedUpBagRetention,
}) {
  if (!bag.isUsedUp(usedG)) return null;
  final last = lastUsedOn(bag, brews);
  // Calendar days, so a daylight-saving change can't move it a day.
  return DateTime(last.year, last.month, last.day + retention.inDays);
}

/// The ids of bags whose time is up as of [now]: used up, with
/// [removalDate] today or earlier.
List<String> expiredBagIds(
  Iterable<Bag> bags,
  Iterable<EspressoBrew> brews,
  DateTime now, {
  Duration retention = usedUpBagRetention,
}) {
  final used = gramsUsedByBag(brews);
  final today = DateTime(now.year, now.month, now.day);
  return [
    for (final bag in bags)
      if (removalDate(bag, used[bag.id] ?? 0, brews, retention: retention)
          case final due?)
        if (!due.isAfter(today)) bag.id,
  ];
}
