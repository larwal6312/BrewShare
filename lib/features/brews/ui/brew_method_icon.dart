import 'package:material_ui/material_ui.dart';

import '../domain/brew_method.dart';

/// The icon shown with each method. Always shown next to the method's name,
/// never on its own.
extension BrewMethodIcon on BrewMethod {
  IconData get icon => switch (this) {
    BrewMethod.espresso => Icons.coffee,
    // A funnel, the closest built-in shape to a pour-over cone.
    BrewMethod.pourOver => Icons.filter_alt_outlined,
    // A teacup with a tea bag tag.
    BrewMethod.tea => Icons.emoji_food_beverage_outlined,
    // A small bowl, the closest built-in shape to a gaiwan.
    BrewMethod.gongfu => Icons.rice_bowl_outlined,
    BrewMethod.drip => Icons.coffee_maker_outlined,
  };
}
