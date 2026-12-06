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

  group('Vessel', () {
    test('the vessels, in order, with stored names that never change', () {
      expect(Vessel.values.map((v) => v.name), [
        'mug',
        'teapot',
        'infuser',
        'gaiwan',
      ]);
    });

    test('labels shown in the UI', () {
      expect(Vessel.values.map((v) => v.label), [
        'Mug',
        'Teapot',
        'Infuser',
        'Gaiwan',
      ]);
    });
  });

  group('TeaAddition', () {
    test('the additions, in order, with stored names that never change', () {
      expect(TeaAddition.values.map((a) => a.name), [
        'milk',
        'honey',
        'lemon',
        'sugar',
      ]);
    });

    test('labels shown in the UI', () {
      expect(TeaAddition.values.map((a) => a.label), [
        'Milk',
        'Honey',
        'Lemon',
        'Sugar',
      ]);
    });
  });

  group('TeaDetails', () {
    const full = TeaDetails(
      waterG: 250,
      steepS: 180,
      vessel: Vessel.teapot,
      additions: [TeaAddition.milk, TeaAddition.honey],
    );

    test('only the water is required', () {
      const bare = TeaDetails(waterG: 250);

      expect(bare.steepS, isNull);
      expect(bare.vessel, isNull);
      expect(bare.additions, isEmpty);
    });

    test('stores every field', () {
      expect(full.waterG, 250);
      expect(full.steepS, 180);
      expect(full.vessel, Vessel.teapot);
      expect(full.additions, [TeaAddition.milk, TeaAddition.honey]);
    });

    test('is a tea', () {
      expect(full.method, BrewMethod.tea);
    });

    group('ratio (leaf to water in)', () {
      test('2.5 g in 250 ml is 100', () {
        expect(full.ratio(2.5), 100);
      });

      test('5 g in 100 ml (gongfu strength) is 20', () {
        expect(const TeaDetails(waterG: 100).ratio(5), 20);
      });

      test('no ratio without leaf', () {
        expect(full.ratio(0), isNull);
        expect(full.ratio(-1), isNull);
      });
    });

    group('copyWith', () {
      test('replaces only the given fields', () {
        final copy = full.copyWith(waterG: 300, steepS: 240);

        expect(copy.waterG, 300);
        expect(copy.steepS, 240);
        expect(copy.vessel, Vessel.teapot);
        expect(copy.additions, [TeaAddition.milk, TeaAddition.honey]);
      });

      test('each field can be replaced', () {
        expect(full.copyWith(vessel: Vessel.mug).vessel, Vessel.mug);
        expect(full.copyWith(additions: [TeaAddition.lemon]).additions, [
          TeaAddition.lemon,
        ]);
      });

      test('with nothing given is an equal copy', () {
        expect(full.copyWith(), full);
      });
    });

    group('equality', () {
      test('same values are equal with the same hash', () {
        // Not const, so the two addition lists are different objects.
        final a = TeaDetails(waterG: 250, additions: [TeaAddition.milk]);
        final b = TeaDetails(waterG: 250, additions: [TeaAddition.milk]);

        expect(a, b);
        expect(a.hashCode, b.hashCode);
      });

      test('any differing field makes them unequal', () {
        expect(full.copyWith(waterG: 251), isNot(full));
        expect(full.copyWith(steepS: 181), isNot(full));
        expect(full.copyWith(vessel: Vessel.mug), isNot(full));
        expect(
          full.copyWith(additions: [TeaAddition.milk]),
          isNot(full),
          reason: 'fewer additions',
        );
        expect(
          full.copyWith(additions: [TeaAddition.honey, TeaAddition.milk]),
          isNot(full),
          reason: 'same additions, other order',
        );
      });

      test('is not equal to something else', () {
        expect(full == Object(), isFalse);
      });
    });

    test('toString names the water and time', () {
      expect(full.toString(), 'TeaDetails(250.0ml water, 180s)');
    });
  });

  group('Steep', () {
    test('holds its time and note', () {
      const steep = Steep(seconds: 25, note: 'sweeter');
      expect(steep.seconds, 25);
      expect(steep.note, 'sweeter');
    });

    test('has no note unless given one', () {
      expect(const Steep(seconds: 20).note, isNull);
    });

    test('two steeps with the same time and note are equal', () {
      expect(
        const Steep(seconds: 20, note: 'a'),
        const Steep(seconds: 20, note: 'a'),
      );
      expect(
        const Steep(seconds: 20, note: 'a').hashCode,
        const Steep(seconds: 20, note: 'a').hashCode,
      );
    });

    test('a different time or note makes them differ', () {
      expect(const Steep(seconds: 20), isNot(const Steep(seconds: 25)));
      expect(
        const Steep(seconds: 20),
        isNot(const Steep(seconds: 20, note: 'a')),
      );
    });

    test('describes itself', () {
      expect(const Steep(seconds: 20).toString(), 'Steep(20s)');
      expect(const Steep(seconds: 20, note: 'a').toString(), 'Steep(20s, a)');
    });
  });

  group('GongfuDetails', () {
    const session = GongfuDetails(
      vesselMl: 100,
      rinse: true,
      steeps: [
        Steep(seconds: 10),
        Steep(seconds: 15, note: 'floral'),
      ],
    );

    test('belongs to gongfu', () {
      expect(session.method, BrewMethod.gongfu);
    });

    test('starts with no rinse and no steeps', () {
      const bare = GongfuDetails(vesselMl: 100);
      expect(bare.rinse, isFalse);
      expect(bare.steeps, isEmpty);
    });

    test('the ratio is leaf to one vessel of water: 5 g in 100 ml is 20', () {
      expect(session.ratio(5), 20);
    });

    test('no ratio for no leaf', () {
      expect(session.ratio(0), isNull);
      expect(session.ratio(-1), isNull);
    });

    test('adds up the steep times', () {
      expect(session.totalSteepS, 25);
      expect(const GongfuDetails(vesselMl: 100).totalSteepS, 0);
    });

    test('equal when every value and steep matches', () {
      const same = GongfuDetails(
        vesselMl: 100,
        rinse: true,
        steeps: [
          Steep(seconds: 10),
          Steep(seconds: 15, note: 'floral'),
        ],
      );
      expect(session, same);
      expect(session.hashCode, same.hashCode);
    });

    test('differs on vessel, rinse, steeps or their order', () {
      expect(session, isNot(session.copyWith(vesselMl: 120)));
      expect(session, isNot(session.copyWith(rinse: false)));
      expect(
        session,
        isNot(session.copyWith(steeps: const [Steep(seconds: 10)])),
      );
      expect(
        session,
        isNot(
          session.copyWith(
            steeps: const [
              Steep(seconds: 15, note: 'floral'),
              Steep(seconds: 10),
            ],
          ),
        ),
      );
    });

    test('copyWith keeps what it is not given', () {
      expect(session.copyWith(), session);
      final copy = session.copyWith(vesselMl: 80);
      expect(copy.vesselMl, 80);
      expect(copy.rinse, isTrue);
      expect(copy.steeps, session.steeps);
    });

    test('describes itself', () {
      expect(
        session.toString(),
        'GongfuDetails(100.0ml, 2 steeps, rinse: true)',
      );
    });
  });

  group('DripDetails', () {
    const drip = DripDetails(
      waterG: 500,
      brewTimeS: 330,
      machine: 'Moccamaster',
    );

    test('belongs to drip', () {
      expect(drip.method, BrewMethod.drip);
    });

    test('brew time and machine are optional', () {
      const bare = DripDetails(waterG: 500);
      expect(bare.brewTimeS, isNull);
      expect(bare.machine, isNull);
    });

    test('the ratio is coffee to water in: 30 g in 500 g is 16.7', () {
      expect(drip.ratio(30), closeTo(16.67, 0.01));
    });

    test('no ratio for no coffee', () {
      expect(drip.ratio(0), isNull);
      expect(drip.ratio(-1), isNull);
    });

    test('equal when every value matches', () {
      const same = DripDetails(
        waterG: 500,
        brewTimeS: 330,
        machine: 'Moccamaster',
      );
      expect(drip, same);
      expect(drip.hashCode, same.hashCode);
    });

    test('differs on water, brew time or machine', () {
      expect(drip, isNot(drip.copyWith(waterG: 600)));
      expect(drip, isNot(drip.copyWith(brewTimeS: 300)));
      expect(drip, isNot(drip.copyWith(machine: 'Bonavita')));
      expect(drip, isNot(const DripDetails(waterG: 500, brewTimeS: 330)));
    });

    test('copyWith keeps what it is not given', () {
      expect(drip.copyWith(), drip);
      final copy = drip.copyWith(waterG: 750);
      expect(copy.waterG, 750);
      expect(copy.brewTimeS, 330);
      expect(copy.machine, 'Moccamaster');
    });

    test('describes itself', () {
      expect(drip.toString(), 'DripDetails(500.0g water, 330s, Moccamaster)');
    });
  });

  group('across methods', () {
    test('details of different methods are never equal', () {
      // Same number in the "main" field, different methods.
      expect(
        const EspressoDetails(yieldG: 250),
        isNot(const PourOverDetails(waterG: 250)),
      );
      expect(
        const PourOverDetails(waterG: 250),
        isNot(const TeaDetails(waterG: 250)),
      );
      // Drip and pour-over share the same water field and number.
      expect(
        const PourOverDetails(waterG: 250),
        isNot(const DripDetails(waterG: 250)),
      );
    });

    test('every method has details that report it', () {
      // A switch over the sealed class must cover every method; this checks
      // each method's details point back at it.
      const all = <BrewDetails>[
        EspressoDetails(yieldG: 36),
        PourOverDetails(waterG: 250),
        TeaDetails(waterG: 250),
        GongfuDetails(vesselMl: 100),
        DripDetails(waterG: 500),
        FrenchPressDetails(waterG: 500),
        AeroPressDetails(waterG: 230),
        ColdBrewDetails(waterG: 800),
      ];

      expect(all.map((d) => d.method).toSet(), BrewMethod.values.toSet());
    });

    test('a switch over the details covers every method', () {
      String describe(BrewDetails details) => switch (details) {
        EspressoDetails(:final yieldG) => 'shot of ${yieldG}g',
        PourOverDetails(:final waterG) => 'pour-over with ${waterG}g',
        TeaDetails(:final waterG) => 'tea in ${waterG}ml',
        GongfuDetails(:final steeps) => 'gongfu, ${steeps.length} steeps',
        DripDetails(:final waterG) => 'drip with ${waterG}g',
        FrenchPressDetails(:final waterG) => 'press with ${waterG}g',
        AeroPressDetails(:final waterG) => 'aero with ${waterG}g',
        ColdBrewDetails(:final waterG) => 'cold with ${waterG}g',
      };

      expect(describe(const EspressoDetails(yieldG: 36)), 'shot of 36.0g');
      expect(
        describe(const PourOverDetails(waterG: 250)),
        'pour-over with 250.0g',
      );
      expect(describe(const TeaDetails(waterG: 250)), 'tea in 250.0ml');
      expect(describe(const GongfuDetails(vesselMl: 100)), 'gongfu, 0 steeps');
      expect(describe(const DripDetails(waterG: 500)), 'drip with 500.0g');
      expect(
        describe(const FrenchPressDetails(waterG: 500)),
        'press with 500.0g',
      );
      expect(describe(const AeroPressDetails(waterG: 230)), 'aero with 230.0g');
    });
  });

  group('FrenchPressDetails', () {
    test('ratio is dose to water in', () {
      expect(
        const FrenchPressDetails(waterG: 500).ratio(30),
        closeTo(16.67, 0.01),
      );
      expect(const FrenchPressDetails(waterG: 500).ratio(0), isNull);
    });

    test('copyWith replaces only what is given and equality follows', () {
      const a = FrenchPressDetails(waterG: 500, steepS: 240);
      expect(
        a.copyWith(steepS: 270),
        const FrenchPressDetails(waterG: 500, steepS: 270),
      );
      expect(a, const FrenchPressDetails(waterG: 500, steepS: 240));
      expect(
        a.hashCode,
        const FrenchPressDetails(waterG: 500, steepS: 240).hashCode,
      );
      expect(a == const FrenchPressDetails(waterG: 500), isFalse);
      expect(a.method, BrewMethod.frenchPress);
    });
  });

  group('AeroPressDetails', () {
    test('ratio is dose to water in, and it is upright unless said', () {
      const a = AeroPressDetails(waterG: 230);
      expect(a.ratio(15), closeTo(15.33, 0.01));
      expect(a.inverted, isFalse);
      expect(a.method, BrewMethod.aeroPress);
    });

    test('copyWith replaces only what is given and equality follows', () {
      const a = AeroPressDetails(waterG: 230, brewTimeS: 120);
      final b = a.copyWith(inverted: true);
      expect(
        b,
        const AeroPressDetails(waterG: 230, brewTimeS: 120, inverted: true),
      );
      expect(a == b, isFalse);
      expect(a.hashCode == b.hashCode, isFalse);
      expect(a.copyWith(waterG: 250).brewTimeS, 120);
    });
  });

  group('ColdBrewDetails', () {
    test('ratio is dose to water in', () {
      expect(const ColdBrewDetails(waterG: 800).ratio(100), 8);
      expect(const ColdBrewDetails(waterG: 800).ratio(0), isNull);
    });

    test('is ready to drink, with no dilution, unless said', () {
      const a = ColdBrewDetails(waterG: 800);
      expect(a.concentrate, isFalse);
      expect(a.dilutionG, isNull);
      expect(a.method, BrewMethod.coldBrew);
    });

    test('copyWith replaces only what is given and equality follows', () {
      const a = ColdBrewDetails(waterG: 800, steepS: 57600);
      final b = a.copyWith(concentrate: true, dilutionG: 400);
      expect(
        b,
        const ColdBrewDetails(
          waterG: 800,
          steepS: 57600,
          concentrate: true,
          dilutionG: 400,
        ),
      );
      expect(a == b, isFalse);
      expect(a.hashCode == b.hashCode, isFalse);
      expect(a.copyWith(waterG: 900).steepS, 57600);
    });
  });
}
