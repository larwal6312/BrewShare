import 'bag_share.dart';
import 'brew_details.dart';
import 'brew_method.dart';
import 'flavor_tag.dart';
import 'ratio.dart';
import 'taste.dart';

export 'ratio.dart';

/// One logged brew: what was dialed in and how it turned out.
///
/// The fields every method shares live here; the rest are in [details], one
/// subclass per method.
///
/// Immutable. Units are stored metric (grams, °C, seconds, bar) and converted
/// only for display.
class Brew {
  const Brew({
    required this.id,
    required this.brewedAt,
    required this.doseG,
    required this.details,
    this.grindSetting,
    this.waterTempC,
    this.rating,
    this.taste,
    this.notes,
    this.beanId,
    this.teaId,
    this.bagShares = const [],
    this.basedOnBrewId,
    this.flavors = const [],
  });

  /// Stable unique id (a UUID string, assigned when the brew is created).
  final String id;

  /// When it was brewed.
  final DateTime brewedAt;

  /// Ground coffee in, in grams.
  final double doseG;

  /// What only this brew's method records (espresso yield, pour-over water,
  /// and so on).
  final BrewDetails details;

  /// Grinder setting. Text, because grinders use numbers, clicks or marks.
  final String? grindSetting;

  /// Water temperature in °C.
  final double? waterTempC;

  /// Overall rating, 1 to 10 (half points allowed).
  final double? rating;

  /// Overall taste: sour, balanced, bitter or weak.
  final Taste? taste;

  /// Free-text notes.
  final String? notes;

  /// The bean used, or null if none was chosen. A bean that has since been
  /// deleted simply no longer matches anything.
  final String? beanId;

  /// The tea used, or null if none was chosen. Like [beanId], a deleted tea
  /// simply no longer matches anything.
  final String? teaId;

  /// Which bags the dose came out of, and how much from each. Empty when no
  /// bean (or no bag) was chosen. Amount left per bag is worked out from these.
  final List<BagShare> bagShares;

  /// The shot this one was repeated from ("same again, but change one
  /// thing"), or null. It keeps pointing there even if that shot is deleted.
  final String? basedOnBrewId;

  /// What was tasted, from the fixed [FlavorTag] list. No repeats.
  final List<FlavorTag> flavors;

  /// How this was brewed.
  BrewMethod get method => details.method;

  /// The espresso details, or null if this isn't an espresso.
  EspressoDetails? get espresso => switch (details) {
    EspressoDetails d => d,
    _ => null,
  };

  /// The pour-over details, or null if this isn't a pour-over.
  PourOverDetails? get pourOver => switch (details) {
    PourOverDetails d => d,
    _ => null,
  };

  /// The tea details, or null if this isn't a tea.
  TeaDetails? get tea => switch (details) {
    TeaDetails d => d,
    _ => null,
  };

  /// The gongfu values, or null when this isn't a gongfu session.
  GongfuDetails? get gongfu => switch (details) {
    GongfuDetails d => d,
    _ => null,
  };

  /// The drip machine values, or null when this isn't a drip brew.
  DripDetails? get drip => switch (details) {
    DripDetails d => d,
    _ => null,
  };

  /// The French press values, or null when this isn't a French press brew.
  FrenchPressDetails? get frenchPress => switch (details) {
    FrenchPressDetails d => d,
    _ => null,
  };

  /// The AeroPress values, or null when this isn't an AeroPress brew.
  AeroPressDetails? get aeroPress => switch (details) {
    AeroPressDetails d => d,
    _ => null,
  };

  /// The cold brew values, or null when this isn't a cold brew.
  ColdBrewDetails? get coldBrew => switch (details) {
    ColdBrewDetails d => d,
    _ => null,
  };

  /// Brew ratio for this method (see [BrewDetails.ratio]).
  double? get ratio => details.ratio(doseG);

  /// Ratio as text like `1:2.0`, or `-` when it can't be calculated.
  String get ratioLabel => formatRatio(ratio);

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  Brew copyWith({
    String? id,
    DateTime? brewedAt,
    double? doseG,
    BrewDetails? details,
    String? grindSetting,
    double? waterTempC,
    double? rating,
    Taste? taste,
    String? notes,
    String? beanId,
    String? teaId,
    List<BagShare>? bagShares,
    String? basedOnBrewId,
    List<FlavorTag>? flavors,
  }) {
    return Brew(
      id: id ?? this.id,
      brewedAt: brewedAt ?? this.brewedAt,
      doseG: doseG ?? this.doseG,
      details: details ?? this.details,
      grindSetting: grindSetting ?? this.grindSetting,
      waterTempC: waterTempC ?? this.waterTempC,
      rating: rating ?? this.rating,
      taste: taste ?? this.taste,
      notes: notes ?? this.notes,
      beanId: beanId ?? this.beanId,
      teaId: teaId ?? this.teaId,
      bagShares: bagShares ?? this.bagShares,
      basedOnBrewId: basedOnBrewId ?? this.basedOnBrewId,
      flavors: flavors ?? this.flavors,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Brew &&
          other.id == id &&
          other.brewedAt == brewedAt &&
          other.doseG == doseG &&
          other.details == details &&
          other.grindSetting == grindSetting &&
          other.waterTempC == waterTempC &&
          other.rating == rating &&
          other.taste == taste &&
          other.notes == notes &&
          other.beanId == beanId &&
          other.teaId == teaId &&
          _sameShares(other.bagShares, bagShares) &&
          other.basedOnBrewId == basedOnBrewId &&
          _sameFlavors(other.flavors, flavors);

  @override
  int get hashCode => Object.hash(
    id,
    brewedAt,
    doseG,
    details,
    grindSetting,
    waterTempC,
    rating,
    taste,
    notes,
    beanId,
    teaId,
    Object.hashAll(bagShares),
    basedOnBrewId,
    Object.hashAll(flavors),
  );

  @override
  String toString() => 'Brew($id, $brewedAt, ${doseG}g in, $details)';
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
