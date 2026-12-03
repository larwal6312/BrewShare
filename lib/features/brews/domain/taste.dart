import 'brew_method.dart';

/// How a brew tasted overall. For espresso it drives the dial-in hint.
///
/// Coffee and tea offer different options (see [forDrink]); [balanced] and
/// [weak] are shared. Stored by [name], so values must never be renamed. Add
/// new ones at the end.
enum Taste {
  sour('Sour'),
  balanced('Balanced'),
  bitter('Bitter'),
  weak('Weak'),
  strong('Strong'),
  astringent('Astringent');

  const Taste(this.label);

  /// Text shown in the UI.
  final String label;

  /// The tastes offered for [kind], in display order.
  static List<Taste> forDrink(DrinkKind kind) => switch (kind) {
    DrinkKind.coffee => const [sour, balanced, bitter, weak],
    DrinkKind.tea => const [weak, balanced, strong, astringent],
  };
}
