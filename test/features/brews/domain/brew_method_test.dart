import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Tea step 2 added tea at the end of each list below.
  test('the methods, in order', () {
    expect(BrewMethod.values, [
      BrewMethod.espresso,
      BrewMethod.pourOver,
      BrewMethod.tea,
      BrewMethod.gongfu,
      BrewMethod.drip,
      BrewMethod.frenchPress,
      BrewMethod.aeroPress,
      BrewMethod.coldBrew,
    ]);
  });

  test('labels shown in the UI', () {
    expect(BrewMethod.espresso.label, 'Espresso');
    expect(BrewMethod.pourOver.label, 'Pour-over');
    expect(BrewMethod.tea.label, 'Tea');
    expect(BrewMethod.gongfu.label, 'Gongfu');
    expect(BrewMethod.drip.label, 'Drip');
    expect(BrewMethod.frenchPress.label, 'French press');
    expect(BrewMethod.aeroPress.label, 'AeroPress');
    expect(BrewMethod.coldBrew.label, 'Cold brew');
  });

  test('stored names never change (the database keeps them)', () {
    expect(BrewMethod.espresso.name, 'espresso');
    expect(BrewMethod.pourOver.name, 'pourOver');
    expect(BrewMethod.tea.name, 'tea');
    expect(BrewMethod.gongfu.name, 'gongfu');
    expect(BrewMethod.drip.name, 'drip');
    expect(BrewMethod.frenchPress.name, 'frenchPress');
    expect(BrewMethod.aeroPress.name, 'aeroPress');
    expect(BrewMethod.coldBrew.name, 'coldBrew');
  });

  test('espresso compares the dose to drink out', () {
    expect(BrewMethod.espresso.ratioBasis, RatioBasis.drinkOut);
  });

  test('pour-over compares the dose to water in', () {
    expect(BrewMethod.pourOver.ratioBasis, RatioBasis.waterIn);
  });

  test('tea compares the leaf to water in', () {
    expect(BrewMethod.tea.ratioBasis, RatioBasis.waterIn);
  });

  test('gongfu compares the leaf to one vessel of water', () {
    expect(BrewMethod.gongfu.ratioBasis, RatioBasis.waterIn);
  });

  test('drip compares the coffee to water in', () {
    expect(BrewMethod.drip.ratioBasis, RatioBasis.waterIn);
  });

  test('French press and AeroPress compare the coffee to water in', () {
    expect(BrewMethod.frenchPress.ratioBasis, RatioBasis.waterIn);
    expect(BrewMethod.aeroPress.ratioBasis, RatioBasis.waterIn);
    expect(BrewMethod.frenchPress.kind, DrinkKind.coffee);
    expect(BrewMethod.aeroPress.kind, DrinkKind.coffee);
  });

  test('cold brew compares the coffee to water in', () {
    expect(BrewMethod.coldBrew.ratioBasis, RatioBasis.waterIn);
    expect(BrewMethod.coldBrew.kind, DrinkKind.coffee);
  });

  test('every method has a non-empty label', () {
    for (final method in BrewMethod.values) {
      expect(method.label, isNotEmpty, reason: method.name);
    }
  });

  group('drink kind', () {
    test('coffee and tea', () {
      expect(DrinkKind.values, [DrinkKind.coffee, DrinkKind.tea]);
    });

    test('espresso, pour-over and drip make coffee', () {
      expect(BrewMethod.espresso.kind, DrinkKind.coffee);
      expect(BrewMethod.pourOver.kind, DrinkKind.coffee);
      expect(BrewMethod.drip.kind, DrinkKind.coffee);
    });

    test('tea and gongfu make tea', () {
      expect(BrewMethod.tea.kind, DrinkKind.tea);
      expect(BrewMethod.gongfu.kind, DrinkKind.tea);
    });
  });
}
