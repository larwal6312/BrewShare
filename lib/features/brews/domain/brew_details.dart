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

/// What a drip machine brew records beyond the shared fields.
final class DripDetails extends BrewDetails {
  const DripDetails({required this.waterG, this.brewTimeS, this.machine});

  /// Water put in the machine, in grams.
  final double waterG;

  /// From switching the machine on until it stopped dripping, in seconds.
  final int? brewTimeS;

  /// Which machine made it, like "Moccamaster". Null when none was given.
  final String? machine;

  @override
  BrewMethod get method => BrewMethod.drip;

  /// Dose to water in: 30 g coffee to 500 g water is 16.7.
  @override
  double? ratio(double doseG) => brewRatio(doseG, waterG);

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  DripDetails copyWith({double? waterG, int? brewTimeS, String? machine}) =>
      DripDetails(
        waterG: waterG ?? this.waterG,
        brewTimeS: brewTimeS ?? this.brewTimeS,
        machine: machine ?? this.machine,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DripDetails &&
          other.waterG == waterG &&
          other.brewTimeS == brewTimeS &&
          other.machine == machine;

  @override
  int get hashCode => Object.hash(waterG, brewTimeS, machine);

  @override
  String toString() => 'DripDetails(${waterG}g water, ${brewTimeS}s, $machine)';
}

/// What a French press brew records beyond the shared fields.
final class FrenchPressDetails extends BrewDetails {
  const FrenchPressDetails({required this.waterG, this.steepS});

  /// Water poured over the coffee, in grams.
  final double waterG;

  /// From pouring until the plunger went down, in seconds.
  final int? steepS;

  @override
  BrewMethod get method => BrewMethod.frenchPress;

  /// Dose to water in: 30 g coffee to 500 g water is 16.7.
  @override
  double? ratio(double doseG) => brewRatio(doseG, waterG);

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  FrenchPressDetails copyWith({double? waterG, int? steepS}) =>
      FrenchPressDetails(
        waterG: waterG ?? this.waterG,
        steepS: steepS ?? this.steepS,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrenchPressDetails &&
          other.waterG == waterG &&
          other.steepS == steepS;

  @override
  int get hashCode => Object.hash(waterG, steepS);

  @override
  String toString() => 'FrenchPressDetails(${waterG}g water, ${steepS}s)';
}

/// What an AeroPress brew records beyond the shared fields.
final class AeroPressDetails extends BrewDetails {
  const AeroPressDetails({
    required this.waterG,
    this.brewTimeS,
    this.inverted = false,
  });

  /// Water poured in, in grams.
  final double waterG;

  /// From pouring until the press was done, in seconds.
  final int? brewTimeS;

  /// Whether it was brewed upside down (the inverted method) and flipped
  /// before pressing.
  final bool inverted;

  @override
  BrewMethod get method => BrewMethod.aeroPress;

  /// Dose to water in: 15 g coffee to 230 g water is 15.3.
  @override
  double? ratio(double doseG) => brewRatio(doseG, waterG);

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  AeroPressDetails copyWith({double? waterG, int? brewTimeS, bool? inverted}) =>
      AeroPressDetails(
        waterG: waterG ?? this.waterG,
        brewTimeS: brewTimeS ?? this.brewTimeS,
        inverted: inverted ?? this.inverted,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AeroPressDetails &&
          other.waterG == waterG &&
          other.brewTimeS == brewTimeS &&
          other.inverted == inverted;

  @override
  int get hashCode => Object.hash(waterG, brewTimeS, inverted);

  @override
  String toString() =>
      'AeroPressDetails(${waterG}g water, ${brewTimeS}s, inverted: $inverted)';
}

/// What a cold brew records beyond the shared fields.
final class ColdBrewDetails extends BrewDetails {
  const ColdBrewDetails({
    required this.waterG,
    this.steepS,
    this.concentrate = false,
    this.dilutionG,
  });

  /// Water the coffee steeped in, in grams.
  final double waterG;

  /// How long it steeped, in seconds. Hours long, so shown in hours.
  final int? steepS;

  /// Whether it was made as a concentrate, to be diluted, instead of ready to
  /// drink.
  final bool concentrate;

  /// Water or milk added to a concentrate to drink it, in grams. Null when
  /// none was written down.
  final double? dilutionG;

  @override
  BrewMethod get method => BrewMethod.coldBrew;

  /// Dose to water in: 100 g coffee to 800 g water is 8.0.
  @override
  double? ratio(double doseG) => brewRatio(doseG, waterG);

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  ColdBrewDetails copyWith({
    double? waterG,
    int? steepS,
    bool? concentrate,
    double? dilutionG,
  }) => ColdBrewDetails(
    waterG: waterG ?? this.waterG,
    steepS: steepS ?? this.steepS,
    concentrate: concentrate ?? this.concentrate,
    dilutionG: dilutionG ?? this.dilutionG,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ColdBrewDetails &&
          other.waterG == waterG &&
          other.steepS == steepS &&
          other.concentrate == concentrate &&
          other.dilutionG == dilutionG;

  @override
  int get hashCode => Object.hash(waterG, steepS, concentrate, dilutionG);

  @override
  String toString() =>
      'ColdBrewDetails(${waterG}g water, ${steepS}s, '
      'concentrate: $concentrate)';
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

/// One steep in a gongfu session: how long it was, and a note if any.
///
/// Immutable.
final class Steep {
  const Steep({required this.seconds, this.note});

  /// How long the water sat on the leaf, in seconds.
  final int seconds;

  /// What it was like, like "sweeter now". Null when none was written.
  final String? note;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Steep && other.seconds == seconds && other.note == note;

  @override
  int get hashCode => Object.hash(seconds, note);

  @override
  String toString() =>
      note == null ? 'Steep(${seconds}s)' : 'Steep(${seconds}s, $note)';
}

/// What a gongfu session records beyond the shared fields: a small vessel
/// filled again and again, so many short steeps of the same leaf. The leaf
/// amount is the brew's dose.
final class GongfuDetails extends BrewDetails {
  const GongfuDetails({
    required this.vesselMl,
    this.rinse = false,
    this.steeps = const [],
  });

  /// How much water the vessel holds, in ml: what each steep uses.
  final double vesselMl;

  /// Whether the leaf was rinsed first (a quick pour that is thrown away).
  final bool rinse;

  /// Every steep, in the order they were made.
  final List<Steep> steeps;

  @override
  BrewMethod get method => BrewMethod.gongfu;

  /// Leaf to one vessel of water: 5 g in a 100 ml gaiwan is 20.
  @override
  double? ratio(double doseG) => brewRatio(doseG, vesselMl);

  /// All the steep times added up, in seconds.
  int get totalSteepS => steeps.fold(0, (sum, s) => sum + s.seconds);

  /// A copy with the given fields replaced. Fields left out keep their value.
  GongfuDetails copyWith({
    double? vesselMl,
    bool? rinse,
    List<Steep>? steeps,
  }) => GongfuDetails(
    vesselMl: vesselMl ?? this.vesselMl,
    rinse: rinse ?? this.rinse,
    steeps: steeps ?? this.steeps,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GongfuDetails &&
          other.vesselMl == vesselMl &&
          other.rinse == rinse &&
          _sameSteeps(other.steeps, steeps);

  @override
  int get hashCode => Object.hash(vesselMl, rinse, Object.hashAll(steeps));

  @override
  String toString() =>
      'GongfuDetails(${vesselMl}ml, ${steeps.length} steeps, rinse: $rinse)';
}

bool _sameSteeps(List<Steep> a, List<Steep> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
