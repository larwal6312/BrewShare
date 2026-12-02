/// Below this many grams left, a bag counts as used up. It is the smallest
/// amount the screens would show as something other than 0 g.
const usedUpBelowG = 0.05;

/// One purchase of a [Bean]: when it was roasted and how much came in the bag.
///
/// Amounts are in grams. How much is left is not stored: it is worked out
/// from the shots counted against the bag (see [leftG]). Immutable.
class Bag {
  const Bag({
    required this.id,
    required this.beanId,
    required this.addedAt,
    this.roastDate,
    this.sizeG,
  });

  /// Stable unique id (a UUID string).
  final String id;

  /// The coffee this bag is of.
  final String beanId;

  /// When the bag was added to the app. Stands in for the roast date when
  /// ordering bags, if the roast date is unknown.
  final DateTime addedAt;

  /// The day it was roasted (date only; the time is ignored).
  final DateTime? roastDate;

  /// Size of the bag when full, in grams.
  final double? sizeG;

  /// The date used to say which bag is older: the roast date if known, else
  /// the day it was added.
  DateTime get ageDate =>
      roastDate ?? DateTime(addedAt.year, addedAt.month, addedAt.day);

  /// Grams left once [usedG] has been taken out of the bag, never below 0.
  /// Null when the bag size is unknown.
  double? leftG(double usedG) {
    final total = sizeG;
    if (total == null) return null;
    final left = total - usedG;
    return left < 0 ? 0 : left;
  }

  /// Share of the bag left once [usedG] is taken out, from 0 to 1. Null when
  /// the bag size is unknown or not above zero.
  double? leftFraction(double usedG) {
    final total = sizeG;
    if (total == null || total <= 0) return null;
    return (leftG(usedG)! / total).clamp(0.0, 1.0);
  }

  /// Whether there is still coffee in it after [usedG]. A bag of unknown size
  /// counts as having some left, since there is no way to tell. Less than
  /// [usedUpBelowG] left counts as used up, since that shows as 0 g.
  bool hasBeansLeft(double usedG) {
    final left = leftG(usedG);
    return left == null || left >= usedUpBelowG;
  }

  /// Whether the bag has run out after [usedG]. A bag of unknown size never
  /// does.
  bool isUsedUp(double usedG) => !hasBeansLeft(usedG);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Bag &&
          other.id == id &&
          other.beanId == beanId &&
          other.addedAt == addedAt &&
          other.roastDate == roastDate &&
          other.sizeG == sizeG;

  @override
  int get hashCode => Object.hash(id, beanId, addedAt, roastDate, sizeG);

  @override
  String toString() => 'Bag($id, bean $beanId)';
}
