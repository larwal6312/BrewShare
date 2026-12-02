/// What a brew's ratio compares the dose against.
enum RatioBasis {
  /// Dose to drink out, as espresso is talked about: 18 g in, 36 g out is
  /// 1:2.0.
  drinkOut,

  /// Dose to water in, as filter coffee is talked about: 15 g coffee to
  /// 250 g water is 1:16.7.
  waterIn,
}

/// How a brew was made.
///
/// The enum [name]s are stored in the database, so they must never be
/// renamed. Add new methods at the end.
enum BrewMethod {
  espresso('Espresso', RatioBasis.drinkOut),
  pourOver('Pour-over', RatioBasis.waterIn);

  const BrewMethod(this.label, this.ratioBasis);

  /// Text shown in the UI.
  final String label;

  /// What the ratio compares the dose against.
  final RatioBasis ratioBasis;
}
