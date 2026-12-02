import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:flutter_test/flutter_test.dart';

final _added = DateTime(2026, 12, 1, 15, 30);

Bag _bag({double? size, DateTime? roast, DateTime? added}) => Bag(
  id: 'g1',
  beanId: 'b1',
  addedAt: added ?? _added,
  roastDate: roast,
  sizeG: size,
);

void main() {
  group('Bag', () {
    test('only id, bean and the day added are required', () {
      final bag = Bag(id: 'g1', beanId: 'b1', addedAt: _added);

      expect(bag.roastDate, isNull);
      expect(bag.sizeG, isNull);
    });

    test('stores every field', () {
      final bag = Bag(
        id: 'g1',
        beanId: 'b1',
        addedAt: _added,
        roastDate: DateTime(2026, 11, 20),
        sizeG: 250,
      );

      expect(bag.id, 'g1');
      expect(bag.beanId, 'b1');
      expect(bag.addedAt, _added);
      expect(bag.roastDate, DateTime(2026, 11, 20));
      expect(bag.sizeG, 250);
    });

    group('ageDate', () {
      test('is the roast date when known', () {
        expect(
          _bag(roast: DateTime(2026, 11, 20)).ageDate,
          DateTime(2026, 11, 20),
        );
      });

      test('falls back to the day it was added, without the time', () {
        expect(_bag().ageDate, DateTime(2026, 12, 1));
      });
    });

    group('leftG', () {
      test('is the bag size minus what has been used', () {
        expect(_bag(size: 250).leftG(0), 250);
        expect(_bag(size: 250).leftG(18), 232);
        expect(_bag(size: 250).leftG(250), 0);
      });

      test('keeps decimals', () {
        expect(_bag(size: 250).leftG(18.5), 231.5);
      });

      test('never goes below 0, even if more was used than the bag holds', () {
        expect(_bag(size: 250).leftG(300), 0);
      });

      test('is null when the bag size is unknown', () {
        expect(_bag().leftG(0), isNull);
        expect(_bag().leftG(100), isNull);
      });
    });

    group('leftFraction', () {
      test('is the share of the bag left', () {
        expect(_bag(size: 250).leftFraction(125), 0.5);
        expect(_bag(size: 250).leftFraction(0), 1);
        expect(_bag(size: 250).leftFraction(250), 0);
      });

      test('is 0 when more was used than the bag holds', () {
        expect(_bag(size: 250).leftFraction(999), 0);
      });

      test('is null when the bag size is unknown', () {
        expect(_bag().leftFraction(10), isNull);
      });

      test('is null when the bag size is zero or negative', () {
        expect(_bag(size: 0).leftFraction(0), isNull);
        expect(_bag(size: -1).leftFraction(0), isNull);
      });
    });

    group('hasBeansLeft and isUsedUp', () {
      test('has beans left while some is left', () {
        expect(_bag(size: 250).hasBeansLeft(0), isTrue);
        expect(_bag(size: 250).hasBeansLeft(249), isTrue);
        expect(_bag(size: 250).isUsedUp(249), isFalse);
      });

      test('is used up once it reaches 0 or goes over', () {
        expect(_bag(size: 250).hasBeansLeft(250), isFalse);
        expect(_bag(size: 250).hasBeansLeft(400), isFalse);
        expect(_bag(size: 250).isUsedUp(250), isTrue);
        expect(_bag(size: 250).isUsedUp(400), isTrue);
      });

      test(
        'less than 0.05 g left counts as used up, since it shows as 0 g',
        () {
          expect(_bag(size: 250).hasBeansLeft(249.96), isFalse);
          expect(_bag(size: 250).hasBeansLeft(249.9), isTrue);
          expect(usedUpBelowG, 0.05);
        },
      );

      test('exactly 0.05 g left still has beans left', () {
        expect(_bag(size: 250).hasBeansLeft(249.95), isTrue);
      });

      test('a bag of unknown size never counts as used up', () {
        expect(_bag().hasBeansLeft(0), isTrue);
        expect(_bag().hasBeansLeft(5000), isTrue);
        expect(_bag().isUsedUp(5000), isFalse);
      });

      test('a bag of size 0 is used up from the start', () {
        expect(_bag(size: 0).isUsedUp(0), isTrue);
      });
    });

    group('equality', () {
      final base = Bag(
        id: 'g1',
        beanId: 'b1',
        addedAt: _added,
        roastDate: DateTime(2026, 11, 20),
        sizeG: 250,
      );

      test('equal when all fields match', () {
        final same = Bag(
          id: 'g1',
          beanId: 'b1',
          addedAt: _added,
          roastDate: DateTime(2026, 11, 20),
          sizeG: 250,
        );
        expect(base, same);
        expect(base.hashCode, same.hashCode);
      });

      test('not equal when any field differs', () {
        Bag change({
          String? id,
          String? beanId,
          DateTime? added,
          DateTime? roast,
          double? size,
        }) => Bag(
          id: id ?? base.id,
          beanId: beanId ?? base.beanId,
          addedAt: added ?? base.addedAt,
          roastDate: roast ?? base.roastDate,
          sizeG: size ?? base.sizeG,
        );

        expect(base, isNot(change(id: 'g2')));
        expect(base, isNot(change(beanId: 'b2')));
        expect(base, isNot(change(added: DateTime(2027))));
        expect(base, isNot(change(roast: DateTime(2026, 11, 21))));
        expect(base, isNot(change(size: 300)));
      });

      test('is not equal to a different type', () {
        // ignore: unrelated_type_equality_checks
        expect(base == 'g1', isFalse);
      });
    });

    test('toString names the bag and its bean', () {
      expect(_bag().toString(), 'Bag(g1, bean b1)');
    });
  });
}
