import 'brew_method.dart';
import 'ratio.dart';

/// The values only one brew method records. Each method has its own subclass,
/// so espresso values can't end up on a pour-over and the other way round.
///
/// Immutable. Units are metric (grams, seconds, bar).
sealed class BrewDetails {
  const BrewDetails();

  /// The method these details belong to.
  BrewMethod get method;

  /// The ratio for a brew with [doseG] in, per the method's [RatioBasis].
  /// Null when the dose is zero or negative.
  double? ratio(double doseG);
}

/// What an espresso shot records beyond the shared fields.
final class EspressoDetails extends BrewDetails {
  const EspressoDetails({
    required this.yieldG,
    this.shotTimeS,
    this.pressureBar,
    this.preinfusionS,
  });

  /// Liquid espresso out, in grams.
  final double yieldG;

  /// Extraction time in seconds.
  final int? shotTimeS;

  /// Pump pressure in bar.
  final double? pressureBar;

  /// Pre-infusion time in seconds.
  final int? preinfusionS;

  @override
  BrewMethod get method => BrewMethod.espresso;

  /// Dose to drink out: 18 g in, 36 g out is 2.0.
  @override
  double? ratio(double doseG) => brewRatio(doseG, yieldG);

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  EspressoDetails copyWith({
    double? yieldG,
    int? shotTimeS,
    double? pressureBar,
    int? preinfusionS,
  }) => EspressoDetails(
    yieldG: yieldG ?? this.yieldG,
    shotTimeS: shotTimeS ?? this.shotTimeS,
    pressureBar: pressureBar ?? this.pressureBar,
    preinfusionS: preinfusionS ?? this.preinfusionS,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EspressoDetails &&
          other.yieldG == yieldG &&
          other.shotTimeS == shotTimeS &&
          other.pressureBar == pressureBar &&
          other.preinfusionS == preinfusionS;

  @override
  int get hashCode => Object.hash(yieldG, shotTimeS, pressureBar, preinfusionS);

  @override
  String toString() => 'EspressoDetails(${yieldG}g out, ${shotTimeS}s)';
}

/// What a pour-over records beyond the shared fields.
final class PourOverDetails extends BrewDetails {
  const PourOverDetails({
    required this.waterG,
    this.bloomWaterG,
    this.bloomS,
    this.pours,
    this.totalTimeS,
  });

  /// All the water poured, bloom included, in grams.
  final double waterG;

  /// Water for the bloom (the first small pour that lets the coffee degas),
  /// in grams.
  final double? bloomWaterG;

  /// How long the bloom lasted, in seconds.
  final int? bloomS;

  /// How many pours after the bloom.
  final int? pours;

  /// From the first pour until the water has drained through, in seconds.
  final int? totalTimeS;

  @override
  BrewMethod get method => BrewMethod.pourOver;

  /// Dose to water in: 15 g coffee to 250 g water is 16.7.
  @override
  double? ratio(double doseG) => brewRatio(doseG, waterG);

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  PourOverDetails copyWith({
    double? waterG,
    double? bloomWaterG,
    int? bloomS,
    int? pours,
    int? totalTimeS,
  }) => PourOverDetails(
    waterG: waterG ?? this.waterG,
    bloomWaterG: bloomWaterG ?? this.bloomWaterG,
    bloomS: bloomS ?? this.bloomS,
    pours: pours ?? this.pours,
    totalTimeS: totalTimeS ?? this.totalTimeS,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PourOverDetails &&
          other.waterG == waterG &&
          other.bloomWaterG == bloomWaterG &&
          other.bloomS == bloomS &&
          other.pours == pours &&
          other.totalTimeS == totalTimeS;

  @override
  int get hashCode =>
      Object.hash(waterG, bloomWaterG, bloomS, pours, totalTimeS);

  @override
  String toString() => 'PourOverDetails(${waterG}g water, ${totalTimeS}s)';
}

/// What the tea was steeped in.
///
/// The enum [name]s are stored in the database, so they must never be
/// renamed. Add new vessels at the end.
enum Vessel {
  mug('Mug'),
  teapot('Teapot'),
  infuser('Infuser'),
  gaiwan('Gaiwan');

  const Vessel(this.label);

  /// Text shown in the UI.
  final String label;
}

/// Something added to the cup after steeping.
///
/// The enum [name]s are stored in the database, so they must never be
/// renamed. Add new additions at the end.
enum TeaAddition {
  milk('Milk'),
  honey('Honey'),
  lemon('Lemon'),
  sugar('Sugar');

  const TeaAddition(this.label);

  /// Text shown in the UI.
  final String label;
}

/// What a tea steeped once records beyond the shared fields. The leaf amount
/// is the brew's dose.
final class TeaDetails extends BrewDetails {
  const TeaDetails({
    required this.waterG,
    this.steepS,
    this.vessel,
    this.additions = const [],
  });

  /// Water poured over the leaf, in grams (shown as ml: 1 g is 1 ml).
  final double waterG;

  /// How long the leaf steeped, in seconds.
  final int? steepS;

  final Vessel? vessel;

  /// What went into the cup, in the order chosen. No repeats.
  final List<TeaAddition> additions;

  @override
  BrewMethod get method => BrewMethod.tea;

  /// Leaf to water in: 2.5 g leaf in 250 ml is 100.
  @override
  double? ratio(double doseG) => brewRatio(doseG, waterG);

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  TeaDetails copyWith({
    double? waterG,
    int? steepS,
    Vessel? vessel,
    List<TeaAddition>? additions,
  }) => TeaDetails(
    waterG: waterG ?? this.waterG,
    steepS: steepS ?? this.steepS,
    vessel: vessel ?? this.vessel,
    additions: additions ?? this.additions,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeaDetails &&
          other.waterG == waterG &&
          other.steepS == steepS &&
          other.vessel == vessel &&
          _sameAdditions(other.additions, additions);

  @override
  int get hashCode =>
      Object.hash(waterG, steepS, vessel, Object.hashAll(additions));

  @override
  String toString() => 'TeaDetails(${waterG}ml water, ${steepS}s)';
}

bool _sameAdditions(List<TeaAddition> a, List<TeaAddition> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
