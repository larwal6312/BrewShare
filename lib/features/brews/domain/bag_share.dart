/// How much of a shot's dose came out of one bag.
///
/// A shot that is bigger than what is left in the oldest bag takes the rest
/// from the next one, so a shot can have more than one share. Immutable.
class BagShare {
  const BagShare({required this.bagId, required this.grams});

  /// The bag the grams came out of.
  final String bagId;

  /// Grams taken from that bag.
  final double grams;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BagShare && other.bagId == bagId && other.grams == grams;

  @override
  int get hashCode => Object.hash(bagId, grams);

  @override
  String toString() => 'BagShare($bagId, ${grams}g)';
}
