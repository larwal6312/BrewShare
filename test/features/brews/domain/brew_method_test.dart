import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the methods, in order', () {
    expect(BrewMethod.values, [BrewMethod.espresso, BrewMethod.pourOver]);
  });

  test('labels shown in the UI', () {
    expect(BrewMethod.espresso.label, 'Espresso');
    expect(BrewMethod.pourOver.label, 'Pour-over');
  });

  test('stored names never change (the database keeps them)', () {
    expect(BrewMethod.espresso.name, 'espresso');
    expect(BrewMethod.pourOver.name, 'pourOver');
  });

  test('espresso compares the dose to drink out', () {
    expect(BrewMethod.espresso.ratioBasis, RatioBasis.drinkOut);
  });

  test('pour-over compares the dose to water in', () {
    expect(BrewMethod.pourOver.ratioBasis, RatioBasis.waterIn);
  });

  test('every method has a non-empty label', () {
    for (final method in BrewMethod.values) {
      expect(method.label, isNotEmpty, reason: method.name);
    }
  });
}
