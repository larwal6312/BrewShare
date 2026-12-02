import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EspressoDetails', () {
    test('required yield is stored and optional fields default to null', () {
      const details = EspressoDetails(yieldG: 36);

      expect(details.yieldG, 36);
      expect(details.shotTimeS, isNull);
      expect(details.pressureBar, isNull);
      expect(details.preinfusionS, isNull);
    });

    test('all fields can be set', () {
      const details = EspressoDetails(
        yieldG: 40,
        shotTimeS: 28,
        pressureBar: 9,
        preinfusionS: 6,
      );

      expect(details.yieldG, 40);
      expect(details.shotTimeS, 28);
      expect(details.pressureBar, 9);
      expect(details.preinfusionS, 6);
    });

    test('belongs to espresso', () {
      expect(const EspressoDetails(yieldG: 36).method, BrewMethod.espresso);
    });

    group('ratio is dose to drink out', () {
      test('18 g in, 36 g out is 2.0', () {
        expect(const EspressoDetails(yieldG: 36).ratio(18), 2.0);
      });

      test('shows as 1:2.0', () {
        expect(
          formatRatio(const EspressoDetails(yieldG: 36).ratio(18)),
          '1:2.0',
        );
      });

      test('zero dose has no ratio', () {
        expect(const EspressoDetails(yieldG: 36).ratio(0), isNull);
      });

      test('negative dose has no ratio', () {
        expect(const EspressoDetails(yieldG: 36).ratio(-1), isNull);
      });

      test('zero yield is a ratio of 0', () {
        expect(const EspressoDetails(yieldG: 0).ratio(18), 0);
      });
    });

    group('copyWith', () {
      const original = EspressoDetails(
        yieldG: 36,
        shotTimeS: 28,
        pressureBar: 9,
        preinfusionS: 6,
      );

      test('with nothing given returns an equal copy', () {
        expect(original.copyWith(), original);
      });

      test('replaces only the given fields', () {
        final copy = original.copyWith(yieldG: 40, shotTimeS: 30);

        expect(copy.yieldG, 40);
        expect(copy.shotTimeS, 30);
        expect(copy.pressureBar, 9);
        expect(copy.preinfusionS, 6);
      });

      test('each field can be replaced', () {
        expect(original.copyWith(pressureBar: 6).pressureBar, 6);
        expect(original.copyWith(preinfusionS: 3).preinfusionS, 3);
      });
    });

    group('equality', () {
      test('same values are equal with the same hash', () {
        const a = EspressoDetails(yieldG: 36, shotTimeS: 28);
        const b = EspressoDetails(yieldG: 36, shotTimeS: 28);

        expect(a, b);
        expect(a.hashCode, b.hashCode);
      });

      test('any differing field makes them unequal', () {
        const base = EspressoDetails(
          yieldG: 36,
          shotTimeS: 28,
          pressureBar: 9,
          preinfusionS: 6,
        );

        expect(base.copyWith(yieldG: 37), isNot(base));
        expect(base.copyWith(shotTimeS: 29), isNot(base));
        expect(base.copyWith(pressureBar: 8), isNot(base));
        expect(base.copyWith(preinfusionS: 5), isNot(base));
      });
    });

    test('toString names the yield and time', () {
      expect(
        const EspressoDetails(yieldG: 36, shotTimeS: 28).toString(),
        'EspressoDetails(36.0g out, 28s)',
      );
    });
  });

  group('PourOverDetails', () {
    test('required water is stored and optional fields default to null', () {
      const details = PourOverDetails(waterG: 250);

      expect(details.waterG, 250);
      expect(details.bloomWaterG, isNull);
      expect(details.bloomS, isNull);
      expect(details.pours, isNull);
      expect(details.totalTimeS, isNull);
    });

    test('all fields can be set', () {
      const details = PourOverDetails(
        waterG: 250,
        bloomWaterG: 45,
        bloomS: 40,
        pours: 3,
        totalTimeS: 190,
      );

      expect(details.waterG, 250);
      expect(details.bloomWaterG, 45);
      expect(details.bloomS, 40);
      expect(details.pours, 3);
      expect(details.totalTimeS, 190);
    });

    test('belongs to pour-over', () {
      expect(const PourOverDetails(waterG: 250).method, BrewMethod.pourOver);
    });

    group('ratio is dose to water in', () {
      test('15 g to 250 g water shows as 1:16.7', () {
        final ratio = const PourOverDetails(waterG: 250).ratio(15);

        expect(ratio, closeTo(16.67, 0.01));
        expect(formatRatio(ratio), '1:16.7');
      });

      test('zero dose has no ratio', () {
        expect(const PourOverDetails(waterG: 250).ratio(0), isNull);
      });

      test('negative dose has no ratio', () {
        expect(const PourOverDetails(waterG: 250).ratio(-5), isNull);
      });
    });

    group('copyWith', () {
      const original = PourOverDetails(
        waterG: 250,
        bloomWaterG: 45,
        bloomS: 40,
        pours: 3,
        totalTimeS: 190,
      );

      test('with nothing given returns an equal copy', () {
        expect(original.copyWith(), original);
      });

      test('replaces only the given fields', () {
        final copy = original.copyWith(waterG: 300, pours: 4);

        expect(copy.waterG, 300);
        expect(copy.pours, 4);
        expect(copy.bloomWaterG, 45);
        expect(copy.bloomS, 40);
        expect(copy.totalTimeS, 190);
      });

      test('each field can be replaced', () {
        expect(original.copyWith(bloomWaterG: 50).bloomWaterG, 50);
        expect(original.copyWith(bloomS: 30).bloomS, 30);
        expect(original.copyWith(totalTimeS: 200).totalTimeS, 200);
      });
    });

    group('equality', () {
      test('same values are equal with the same hash', () {
        const a = PourOverDetails(waterG: 250, pours: 3);
        const b = PourOverDetails(waterG: 250, pours: 3);

        expect(a, b);
        expect(a.hashCode, b.hashCode);
      });

      test('any differing field makes them unequal', () {
        const base = PourOverDetails(
          waterG: 250,
          bloomWaterG: 45,
          bloomS: 40,
          pours: 3,
          totalTimeS: 190,
        );

        expect(base.copyWith(waterG: 251), isNot(base));
        expect(base.copyWith(bloomWaterG: 46), isNot(base));
        expect(base.copyWith(bloomS: 41), isNot(base));
        expect(base.copyWith(pours: 2), isNot(base));
        expect(base.copyWith(totalTimeS: 191), isNot(base));
      });
    });

    test('toString names the water and time', () {
      expect(
        const PourOverDetails(waterG: 250, totalTimeS: 190).toString(),
        'PourOverDetails(250.0g water, 190s)',
      );
    });
  });

  group('across methods', () {
    test('espresso and pour-over details are never equal', () {
      // Same number in the "main" field, different methods.
      expect(
        const EspressoDetails(yieldG: 250),
        isNot(const PourOverDetails(waterG: 250)),
      );
    });

    test('every method has details that report it', () {
      // A switch over the sealed class must cover every method; this checks
      // each method's details point back at it.
      const all = <BrewDetails>[
        EspressoDetails(yieldG: 36),
        PourOverDetails(waterG: 250),
      ];

      expect(all.map((d) => d.method).toSet(), BrewMethod.values.toSet());
    });

    test('a switch over the details covers every method', () {
      String describe(BrewDetails details) => switch (details) {
        EspressoDetails(:final yieldG) => 'shot of ${yieldG}g',
        PourOverDetails(:final waterG) => 'pour-over with ${waterG}g',
      };

      expect(describe(const EspressoDetails(yieldG: 36)), 'shot of 36.0g');
      expect(
        describe(const PourOverDetails(waterG: 250)),
        'pour-over with 250.0g',
      );
    });
  });
}
