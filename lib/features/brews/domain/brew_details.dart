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
