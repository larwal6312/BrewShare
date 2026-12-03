import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Taste', () {
    test('keeps the coffee options first and adds tea ones at the end', () {
      expect(Taste.values, [
        Taste.sour,
        Taste.balanced,
        Taste.bitter,
        Taste.weak,
        Taste.strong,
        Taste.astringent,
      ]);
    });

    test('labels are human readable', () {
      expect(Taste.sour.label, 'Sour');
      expect(Taste.balanced.label, 'Balanced');
      expect(Taste.bitter.label, 'Bitter');
      expect(Taste.weak.label, 'Weak');
      expect(Taste.strong.label, 'Strong');
      expect(Taste.astringent.label, 'Astringent');
    });

    test('saved names stay stable', () {
      // Renaming one of these would lose the taste from saved brews.
      expect(Taste.values.map((t) => t.name), [
        'sour',
        'balanced',
        'bitter',
        'weak',
        'strong',
        'astringent',
      ]);
    });
  });

  group('Taste.forDrink', () {
    test('coffee keeps its four options, in the same order', () {
      expect(Taste.forDrink(DrinkKind.coffee), [
        Taste.sour,
        Taste.balanced,
        Taste.bitter,
        Taste.weak,
      ]);
    });

    test('tea goes from weak through balanced to strong and astringent', () {
      expect(Taste.forDrink(DrinkKind.tea), [
        Taste.weak,
        Taste.balanced,
        Taste.strong,
        Taste.astringent,
      ]);
    });

    test('balanced and weak are shared, nothing else is', () {
      final coffee = Taste.forDrink(DrinkKind.coffee).toSet();
      final tea = Taste.forDrink(DrinkKind.tea).toSet();
      expect(coffee.intersection(tea), {Taste.balanced, Taste.weak});
    });

    test('every taste is offered for some drink', () {
      final offered = {
        for (final kind in DrinkKind.values) ...Taste.forDrink(kind),
      };
      expect(offered, Taste.values.toSet());
    });
  });
}
