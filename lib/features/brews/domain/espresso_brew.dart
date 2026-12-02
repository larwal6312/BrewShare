import 'bag_share.dart';
import 'flavor_tag.dart';
import 'taste.dart';

/// Brew ratio as yield divided by dose, so 18 g in and 36 g out is 2.0.
///
/// Null when the dose is zero or negative, since the ratio is meaningless.
double? brewRatio(double doseG, double yieldG) =>
    doseG > 0 ? yieldG / doseG : null;

/// Ratio as text like `1:2.0`, or `-` when it can't be calculated.
String formatRatio(double? ratio) =>
    ratio == null ? '-' : '1:${ratio.toStringAsFixed(1)}';

/// One logged espresso shot: what was dialed in and how it turned out.
///
/// Immutable. Units are stored metric (grams, °C, seconds, bar) and converted
/// only for display.
class EspressoBrew {
  const EspressoBrew({
    required this.id,
    required this.brewedAt,
    required this.doseG,
    required this.yieldG,
    this.shotTimeS,
    this.grindSetting,
    this.waterTempC,
    this.pressureBar,
    this.preinfusionS,
    this.rating,
    this.taste,
    this.notes,
    this.beanId,
    this.bagShares = const [],
    this.basedOnBrewId,
    this.flavors = const [],
  });

  /// Stable unique id (a UUID string, assigned when the brew is created).
  final String id;

  /// When the shot was pulled.
  final DateTime brewedAt;

  /// Ground coffee in, in grams.
  final double doseG;

  /// Liquid espresso out, in grams.
  final double yieldG;

  /// Extraction time in seconds.
  final int? shotTimeS;

  /// Grinder setting. Text, because grinders use numbers, clicks or marks.
  final String? grindSetting;

  /// Water temperature in °C.
  final double? waterTempC;

  /// Pump pressure in bar.
  final double? pressureBar;

  /// Pre-infusion time in seconds.
  final int? preinfusionS;

  /// Overall rating, 1 to 10 (half points allowed).
  final double? rating;

  /// Overall taste: sour, balanced, bitter or weak.
  final Taste? taste;

  /// Free-text notes.
  final String? notes;

  /// The bean used, or null if none was chosen. A bean that has since been
  /// deleted simply no longer matches anything.
  final String? beanId;

  /// Which bags the dose came out of, and how much from each. Empty when no
  /// bean (or no bag) was chosen. Amount left per bag is worked out from these.
  final List<BagShare> bagShares;

  /// The shot this one was repeated from ("same again, but change one
  /// thing"), or null. It keeps pointing there even if that shot is deleted.
  final String? basedOnBrewId;

  /// What was tasted, from the fixed [FlavorTag] list. No repeats.
  final List<FlavorTag> flavors;

  /// Brew ratio as yield divided by dose. See [brewRatio].
  double? get ratio => brewRatio(doseG, yieldG);

  /// Ratio as text like `1:2.0`, or `-` when it can't be calculated.
  String get ratioLabel => formatRatio(ratio);

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  EspressoBrew copyWith({
    String? id,
    DateTime? brewedAt,
    double? doseG,
    double? yieldG,
    int? shotTimeS,
    String? grindSetting,
    double? waterTempC,
    double? pressureBar,
    int? preinfusionS,
    double? rating,
    Taste? taste,
    String? notes,
    String? beanId,
    List<BagShare>? bagShares,
    String? basedOnBrewId,
    List<FlavorTag>? flavors,
  }) {
    return EspressoBrew(
      id: id ?? this.id,
      brewedAt: brewedAt ?? this.brewedAt,
      doseG: doseG ?? this.doseG,
      yieldG: yieldG ?? this.yieldG,
      shotTimeS: shotTimeS ?? this.shotTimeS,
      grindSetting: grindSetting ?? this.grindSetting,
      waterTempC: waterTempC ?? this.waterTempC,
      pressureBar: pressureBar ?? this.pressureBar,
      preinfusionS: preinfusionS ?? this.preinfusionS,
      rating: rating ?? this.rating,
      taste: taste ?? this.taste,
      notes: notes ?? this.notes,
      beanId: beanId ?? this.beanId,
      bagShares: bagShares ?? this.bagShares,
      basedOnBrewId: basedOnBrewId ?? this.basedOnBrewId,
      flavors: flavors ?? this.flavors,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EspressoBrew &&
          other.id == id &&
          other.brewedAt == brewedAt &&
          other.doseG == doseG &&
          other.yieldG == yieldG &&
          other.shotTimeS == shotTimeS &&
          other.grindSetting == grindSetting &&
          other.waterTempC == waterTempC &&
          other.pressureBar == pressureBar &&
          other.preinfusionS == preinfusionS &&
          other.rating == rating &&
          other.taste == taste &&
          other.notes == notes &&
          other.beanId == beanId &&
          _sameShares(other.bagShares, bagShares) &&
          other.basedOnBrewId == basedOnBrewId &&
          _sameFlavors(other.flavors, flavors);

  @override
  int get hashCode => Object.hash(
    id,
    brewedAt,
    doseG,
    yieldG,
    shotTimeS,
    grindSetting,
    waterTempC,
    pressureBar,
    preinfusionS,
    rating,
    taste,
    notes,
    beanId,
    Object.hashAll(bagShares),
    basedOnBrewId,
    Object.hashAll(flavors),
  );

  @override
  String toString() =>
      'EspressoBrew($id, $brewedAt, ${doseG}g in, ${yieldG}g out, ${shotTimeS}s)';
}

bool _sameShares(List<BagShare> a, List<BagShare> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _sameFlavors(List<FlavorTag> a, List<FlavorTag> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
