import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:flutter_test/flutter_test.dart';

Brew _brew({double dose = 18, double out = 36}) => Brew(
  id: 'b1',
  brewedAt: DateTime(2026, 12, 1, 8, 30),
  doseG: dose,
  details: EspressoDetails(yieldG: out),
);

Brew _pourOver({double dose = 15}) => Brew(
  id: 'p1',
  brewedAt: DateTime(2026, 12, 1, 9),
  doseG: dose,
  details: const PourOverDetails(waterG: 250),
);

Brew _tea({double leaf = 2.5}) => Brew(
  id: 't1',
  brewedAt: DateTime(2026, 12, 1, 16),
  doseG: leaf,
  details: const TeaDetails(waterG: 250, steepS: 180),
  teaId: 'tea-1',
);

void main() {
  group('construction', () {
    test('required fields are stored and optional fields default to null', () {
      final brew = _brew();

      expect(brew.id, 'b1');
      expect(brew.brewedAt, DateTime(2026, 12, 1, 8, 30));
      expect(brew.doseG, 18);
      expect(brew.details, const EspressoDetails(yieldG: 36));
      expect(brew.grindSetting, isNull);
      expect(brew.waterTempC, isNull);
      expect(brew.rating, isNull);
      expect(brew.taste, isNull);
      expect(brew.notes, isNull);
      expect(brew.beanId, isNull);
      expect(brew.teaId, isNull);
      expect(brew.bagShares, isEmpty);
      expect(brew.basedOnBrewId, isNull);
      expect(brew.flavors, isEmpty);
    });

    test('all optional fields can be set', () {
      final brew = Brew(
        id: 'b2',
        brewedAt: DateTime(2026, 12, 1),
        doseG: 18,
        details: EspressoDetails(
          yieldG: 36,
          shotTimeS: 28,
          pressureBar: 9,
          preinfusionS: 6,
        ),
        grindSetting: '14',
        waterTempC: 93,
        rating: 8.5,
        taste: Taste.balanced,
        notes: 'Sweet',
        beanId: 'bean-1',
        bagShares: const [
          BagShare(bagId: 'g1', grams: 10),
          BagShare(bagId: 'g2', grams: 8),
        ],
      );

      expect(brew.espresso!.shotTimeS, 28);
      expect(brew.grindSetting, '14');
      expect(brew.waterTempC, 93);
      expect(brew.espresso!.pressureBar, 9);
      expect(brew.espresso!.preinfusionS, 6);
      expect(brew.rating, 8.5);
      expect(brew.taste, Taste.balanced);
      expect(brew.notes, 'Sweet');
      expect(brew.beanId, 'bean-1');
      expect(brew.bagShares, const [
        BagShare(bagId: 'g1', grams: 10),
        BagShare(bagId: 'g2', grams: 8),
      ]);
    });
  });

  group('method and details', () {
    test('an espresso brew reports espresso', () {
      final brew = _brew();

      expect(brew.method, BrewMethod.espresso);
      expect(brew.espresso, const EspressoDetails(yieldG: 36));
      expect(brew.pourOver, isNull);
      expect(brew.tea, isNull);
    });

    test('a pour-over brew reports pour-over', () {
      final brew = _pourOver();

      expect(brew.method, BrewMethod.pourOver);
      expect(brew.pourOver, const PourOverDetails(waterG: 250));
      expect(brew.espresso, isNull);
      expect(brew.tea, isNull);
    });

    test('a tea brew reports tea', () {
      final brew = _tea();

      expect(brew.method, BrewMethod.tea);
      expect(brew.tea, const TeaDetails(waterG: 250, steepS: 180));
      expect(brew.espresso, isNull);
      expect(brew.pourOver, isNull);
    });

    test('a gongfu brew reports gongfu', () {
      final brew = Brew(
        id: 'g',
        brewedAt: DateTime(2026, 12, 3),
        doseG: 5,
        details: const GongfuDetails(vesselMl: 100),
      );

      expect(brew.method, BrewMethod.gongfu);
      expect(brew.gongfu, const GongfuDetails(vesselMl: 100));
      expect(brew.tea, isNull);
      expect(brew.espresso, isNull);
      expect(brew.pourOver, isNull);
      expect(brew.ratioLabel, '1:20.0');
    });

    test('other brews have no gongfu values', () {
      expect(_tea().gongfu, isNull);
      expect(_pourOver().gongfu, isNull);
    });

    test('a drip brew reports drip', () {
      final brew = Brew(
        id: 'd',
        brewedAt: DateTime(2026, 12, 4),
        doseG: 30,
        details: const DripDetails(waterG: 500, machine: 'Moccamaster'),
      );

      expect(brew.method, BrewMethod.drip);
      expect(brew.drip, const DripDetails(waterG: 500, machine: 'Moccamaster'));
      expect(brew.pourOver, isNull);
      expect(brew.espresso, isNull);
      expect(brew.tea, isNull);
      expect(brew.gongfu, isNull);
      expect(brew.ratioLabel, '1:16.7');
    });

    test('other brews have no drip values', () {
      expect(_brew().drip, isNull);
      expect(_pourOver().drip, isNull);
      expect(_tea().drip, isNull);
    });

    test('a tea brew keeps the tea it was made with', () {
      expect(_tea().teaId, 'tea-1');
    });
  });

  group('ratio', () {
    test('for a tea is water divided by leaf', () {
      expect(_tea().ratio, 100);
      expect(_tea().ratioLabel, '1:100.0');
    });

    test('for a tea is null without leaf', () {
      expect(_tea(leaf: 0).ratio, isNull);
    });

    test('for a pour-over is water divided by dose', () {
      expect(_pourOver().ratio, closeTo(16.67, 0.01));
      expect(_pourOver().ratioLabel, '1:16.7');
    });

    test('for a pour-over is null when dose is zero', () {
      expect(_pourOver(dose: 0).ratio, isNull);
    });

    test('is yield divided by dose', () {
      expect(_brew(dose: 18, out: 36).ratio, 2.0);
      expect(_brew(dose: 20, out: 50).ratio, 2.5);
    });

    test('can be below 1 for a very short shot', () {
      expect(_brew(dose: 18, out: 9).ratio, 0.5);
    });

    test('is null when dose is zero', () {
      expect(_brew(dose: 0, out: 36).ratio, isNull);
    });

    test('is null when dose is negative', () {
      expect(_brew(dose: -5, out: 36).ratio, isNull);
    });

    test('is 0 when yield is zero and dose is valid', () {
      expect(_brew(dose: 18, out: 0).ratio, 0);
    });
  });

  group('ratioLabel', () {
    test('formats with one decimal', () {
      expect(_brew(dose: 18, out: 36).ratioLabel, '1:2.0');
      expect(_brew(dose: 18, out: 45).ratioLabel, '1:2.5');
    });

    test('rounds to one decimal', () {
      expect(_brew(dose: 18, out: 39).ratioLabel, '1:2.2');
      expect(_brew(dose: 17, out: 36).ratioLabel, '1:2.1');
    });

    test('shows a dash when the ratio cannot be calculated', () {
      expect(_brew(dose: 0, out: 36).ratioLabel, '-');
    });
  });

  group('copyWith', () {
    test('with no arguments returns an equal copy', () {
      final brew = _brew();
      expect(brew.copyWith(), brew);
    });

    test('replaces only the given fields', () {
      final brew = Brew(
        id: 'b1',
        brewedAt: DateTime(2026, 12, 1),
        doseG: 18,
        details: EspressoDetails(yieldG: 36),
        grindSetting: '14',
        taste: Taste.sour,
      );

      final tweaked = brew.copyWith(
        grindSetting: '12',
        details: const EspressoDetails(yieldG: 38),
      );

      expect(tweaked.grindSetting, '12');
      expect(tweaked.espresso!.yieldG, 38);
      expect(tweaked.doseG, 18);
      expect(tweaked.taste, Taste.sour);
      expect(tweaked.id, 'b1');
      expect(brew.grindSetting, '14', reason: 'original is unchanged');
    });

    test('can set every field', () {
      final copy = _brew().copyWith(
        id: 'b9',
        brewedAt: DateTime(2027),
        doseG: 19,
        details: const PourOverDetails(waterG: 300),
        grindSetting: '10',
        waterTempC: 94,
        rating: 7,
        taste: Taste.bitter,
        notes: 'Harsh',
        beanId: 'bean-9',
        teaId: 'tea-9',
        bagShares: const [BagShare(bagId: 'g9', grams: 19)],
        basedOnBrewId: 'older-shot',
        flavors: const [FlavorTag.citrus],
      );

      expect(copy.id, 'b9');
      expect(copy.brewedAt, DateTime(2027));
      expect(copy.doseG, 19);
      expect(copy.details, const PourOverDetails(waterG: 300));
      expect(copy.method, BrewMethod.pourOver);
      expect(copy.grindSetting, '10');
      expect(copy.waterTempC, 94);
      expect(copy.rating, 7);
      expect(copy.taste, Taste.bitter);
      expect(copy.notes, 'Harsh');
      expect(copy.beanId, 'bean-9');
      expect(copy.teaId, 'tea-9');
      expect(copy.bagShares, const [BagShare(bagId: 'g9', grams: 19)]);
      expect(copy.basedOnBrewId, 'older-shot');
      expect(copy.flavors, [FlavorTag.citrus]);
    });
  });

  group('equality', () {
    test('equal when all fields match', () {
      expect(_brew(), _brew());
      expect(_brew().hashCode, _brew().hashCode);
    });

    test('not equal when any field differs', () {
      final base = _brew();
      expect(base, isNot(base.copyWith(id: 'other')));
      expect(base, isNot(base.copyWith(brewedAt: DateTime(2030))));
      expect(base, isNot(base.copyWith(doseG: 19)));
      expect(
        base,
        isNot(base.copyWith(details: const EspressoDetails(yieldG: 40))),
      );
      expect(
        base,
        isNot(
          base.copyWith(
            details: const EspressoDetails(yieldG: 36, shotTimeS: 28),
          ),
        ),
      );
      expect(
        base,
        isNot(base.copyWith(details: const PourOverDetails(waterG: 36))),
        reason: 'same number, different method',
      );
      expect(base, isNot(base.copyWith(grindSetting: '14')));
      expect(base, isNot(base.copyWith(waterTempC: 93)));
      expect(base, isNot(base.copyWith(rating: 8)));
      expect(base, isNot(base.copyWith(taste: Taste.weak)));
      expect(base, isNot(base.copyWith(notes: 'x')));
      expect(base, isNot(base.copyWith(beanId: 'bean-1')));
      expect(base, isNot(base.copyWith(teaId: 'tea-1')));
      expect(
        base.copyWith(teaId: 'tea-1').hashCode,
        isNot(base.hashCode),
        reason: 'the tea is part of the hash',
      );
      expect(
        base,
        isNot(base.copyWith(details: const TeaDetails(waterG: 36))),
        reason: 'same number, tea instead of espresso',
      );
      expect(base, isNot(base.copyWith(basedOnBrewId: 'older')));
      expect(base, isNot(base.copyWith(flavors: const [FlavorTag.honey])));
      expect(
        base.copyWith(flavors: const [FlavorTag.honey]),
        base.copyWith(flavors: const [FlavorTag.honey]),
      );
      expect(
        base.copyWith(flavors: const [FlavorTag.honey]).hashCode,
        base.copyWith(flavors: const [FlavorTag.honey]).hashCode,
      );
      expect(
        base,
        isNot(base.copyWith(bagShares: const [BagShare(bagId: 'g', grams: 1)])),
      );
    });

    test('is not equal to a different type', () {
      // ignore: unrelated_type_equality_checks
      expect(_brew() == 'b1', isFalse);
    });
  });

  test('toString includes id and the key numbers', () {
    expect(_brew().toString(), contains('b1'));
    expect(_brew().toString(), contains('18.0g in'));
    expect(_brew().toString(), contains('36.0g out'));
    expect(_pourOver().toString(), contains('250.0g water'));
  });

  group('brewRatio and formatRatio', () {
    test('brewRatio divides yield by dose', () {
      expect(brewRatio(18, 36), 2.0);
      expect(brewRatio(20, 50), 2.5);
    });

    test('brewRatio is null for zero or negative dose', () {
      expect(brewRatio(0, 36), isNull);
      expect(brewRatio(-1, 36), isNull);
    });

    test('formatRatio formats with one decimal or a dash', () {
      expect(formatRatio(2.0), '1:2.0');
      expect(formatRatio(2.25), '1:2.3');
      expect(formatRatio(null), '-');
    });
  });

  group('bag shares in equality', () {
    Brew withShares(List<BagShare> shares) => Brew(
      id: 'b1',
      brewedAt: DateTime(2026, 12, 1, 8, 30),
      doseG: 18,
      details: EspressoDetails(yieldG: 36),
      bagShares: shares,
    );

    test('the same shares in the same order are equal', () {
      final a = withShares(const [
        BagShare(bagId: 'a', grams: 10),
        BagShare(bagId: 'b', grams: 8),
      ]);
      final b = withShares(const [
        BagShare(bagId: 'a', grams: 10),
        BagShare(bagId: 'b', grams: 8),
      ]);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('a different number of shares is not equal', () {
      expect(
        withShares(const [BagShare(bagId: 'a', grams: 18)]),
        isNot(
          withShares(const [
            BagShare(bagId: 'a', grams: 10),
            BagShare(bagId: 'b', grams: 8),
          ]),
        ),
      );
    });

    test('different grams or bags are not equal', () {
      final base = withShares(const [BagShare(bagId: 'a', grams: 18)]);

      expect(base, isNot(withShares(const [BagShare(bagId: 'a', grams: 17)])));
      expect(base, isNot(withShares(const [BagShare(bagId: 'b', grams: 18)])));
    });

    test('no shares is not equal to some', () {
      expect(
        withShares(const []),
        isNot(withShares(const [BagShare(bagId: 'a', grams: 18)])),
      );
    });
  });
}
