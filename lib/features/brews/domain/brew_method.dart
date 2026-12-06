/// What a brew's ratio compares the dose against.
enum RatioBasis {
  /// Dose to drink out, as espresso is talked about: 18 g in, 36 g out is
  /// 1:2.0.
  drinkOut,

  /// Dose to water in, as filter coffee and tea are talked about: 15 g coffee
  /// to 250 g water is 1:16.7.
  waterIn,
}

/// Which drink a method makes.
enum DrinkKind { coffee, tea }

/// How a brew was made.
///
/// The enum [name]s are stored in the database, so they must never be
/// renamed. Add new methods at the end.
enum BrewMethod {
  espresso('Espresso', RatioBasis.drinkOut, DrinkKind.coffee),
  pourOver('Pour-over', RatioBasis.waterIn, DrinkKind.coffee),

  /// Tea steeped once, in a mug, teapot or infuser ("western" style).
  tea('Tea', RatioBasis.waterIn, DrinkKind.tea),

  /// Tea in a small gaiwan or pot, steeped many times in a row (a session).
  gongfu('Gongfu', RatioBasis.waterIn, DrinkKind.tea),

  /// Coffee from an automatic drip machine (a batch brewer): the machine does
  /// the pouring.
  drip('Drip', RatioBasis.waterIn, DrinkKind.coffee),

  /// Coffee steeped in a jug and pressed through a metal mesh.
  frenchPress('French press', RatioBasis.waterIn, DrinkKind.coffee),

  /// Coffee steeped in a small plunger brewer and pressed through a paper
  /// filter, upright or upside down.
  aeroPress('AeroPress', RatioBasis.waterIn, DrinkKind.coffee),

  /// Coffee steeped cold for many hours, then strained. Made as a concentrate
  /// to dilute, or ready to drink.
  coldBrew('Cold brew', RatioBasis.waterIn, DrinkKind.coffee);

  const BrewMethod(this.label, this.ratioBasis, this.kind);

  /// Text shown in the UI.
  final String label;

  /// What the ratio compares the dose against.
  final RatioBasis ratioBasis;

  /// Which drink it makes.
  final DrinkKind kind;
}
