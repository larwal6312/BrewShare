import '../../../core/format/date_format.dart';
import 'bag.dart';

/// How a bag is named on screen: "Roasted Nov 21, 2026", or "Added Dec 1, 2026"
/// when the roast date isn't known.
String bagLabel(Bag bag) {
  final roast = bag.roastDate;
  return roast != null
      ? 'Roasted ${formatDate(roast)}'
      : 'Added ${formatDate(bag.addedAt)}';
}
