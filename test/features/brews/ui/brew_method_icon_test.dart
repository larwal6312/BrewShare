import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/ui/brew_method_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('espresso is a cup', () {
    expect(BrewMethod.espresso.icon, Icons.coffee);
  });

  test('pour-over is a funnel', () {
    expect(BrewMethod.pourOver.icon, Icons.filter_alt_outlined);
  });

  test('tea is a teacup', () {
    expect(BrewMethod.tea.icon, Icons.emoji_food_beverage_outlined);
  });

  test('gongfu is a small bowl, like a gaiwan', () {
    expect(BrewMethod.gongfu.icon, Icons.rice_bowl_outlined);
  });

  test('drip is a coffee maker', () {
    expect(BrewMethod.drip.icon, Icons.coffee_maker_outlined);
  });

  test('every method has its own icon', () {
    final icons = BrewMethod.values.map((m) => m.icon).toSet();
    expect(icons, hasLength(BrewMethod.values.length));
  });
}
