import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bag_selection.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/shares.dart';

Bag _bag(String id, {DateTime? roast, double? size = 250, DateTime? added}) =>
    Bag(
      id: id,
      beanId: 'bean',
      addedAt: added ?? DateTime(2026, 12, 1, 9),
      roastDate: roast,
      sizeG: size,
    );

Brew _shot(
  String id, {
  String? bag,
  double dose = 18,
  List<BagShare>? shares,
  DateTime? at,
}) => Brew(
  id: id,
  brewedAt: at ?? DateTime(2026, 12, 1, 8),
  doseG: dose,
  details: EspressoDetails(yieldG: 36),
  bagShares: shares ?? wholeFrom(bag, dose),
);

List<String> _ids(Iterable<Bag> bags) => bags.map((b) => b.id).toList();

void main() {
  group('gramsUsedByBag', () {
    test('is empty when there are no shots', () {
      expect(gramsUsedByBag([]), isEmpty);
    });

    test('adds up the doses of shots for each bag', () {
      final used = gramsUsedByBag([
        _shot('1', bag: 'a', dose: 18),
        _shot('2', bag: 'a', dose: 17.5),
        _shot('3', bag: 'b', dose: 20),
      ]);

      expect(used, {'a': 35.5, 'b': 20});
    });

    test('counts a pour-over\'s dose like a shot\'s', () {
      final used = gramsUsedByBag([
        _shot('1', bag: 'a', dose: 18),
        Brew(
          id: 'p',
          brewedAt: DateTime(2026, 12, 1, 9),
          doseG: 15,
          details: const PourOverDetails(waterG: 250),
          bagShares: const [BagShare(bagId: 'a', grams: 15)],
        ),
      ]);

      expect(used, {'a': 33});
    });

    test('ignores shots with no bag', () {
      final used = gramsUsedByBag([_shot('1'), _shot('2', bag: 'a')]);

      expect(used, {'a': 18});
    });

    test('a shot split across two bags counts for each bag', () {
      final used = gramsUsedByBag([
        _shot(
          '1',
          shares: const [
            BagShare(bagId: 'old', grams: 10),
            BagShare(bagId: 'new', grams: 8),
          ],
        ),
      ]);

      expect(used, {'old': 10, 'new': 8});
    });

    test('follows an edit: changing the shares changes the totals', () {
      final before = [_shot('1', bag: 'a', dose: 18)];
      final after = [_shot('1', bag: 'a', dose: 20)];

      expect(gramsUsedByBag(before)['a'], 18);
      expect(gramsUsedByBag(after)['a'], 20);
    });

    test('follows a delete: shots no longer passed in no longer count', () {
      final shots = [_shot('1', bag: 'a'), _shot('2', bag: 'a')];

      expect(gramsUsedByBag(shots)['a'], 36);
      expect(gramsUsedByBag(shots.sublist(1))['a'], 18);
      expect(gramsUsedByBag(const []), isEmpty);
    });
  });

  group('oldestFirst', () {
    test('orders by roast date', () {
      final bags = [
        _bag('new', roast: DateTime(2026, 11, 28)),
        _bag('old', roast: DateTime(2026, 10, 3)),
        _bag('mid', roast: DateTime(2026, 11, 10)),
      ];

      expect(_ids(oldestFirst(bags)), ['old', 'mid', 'new']);
    });

    test('uses the day added for a bag with no roast date', () {
      final bags = [
        _bag('dated', roast: DateTime(2026, 11, 20)),
        _bag('undated-old', added: DateTime(2026, 11, 1)),
        _bag('undated-new', added: DateTime(2026, 12, 5)),
      ];

      expect(_ids(oldestFirst(bags)), ['undated-old', 'dated', 'undated-new']);
    });

    test('breaks ties by who was added first, then by id', () {
      final bags = [
        _bag('c', roast: DateTime(2026, 11, 1), added: DateTime(2026, 12, 3)),
        _bag('b', roast: DateTime(2026, 11, 1), added: DateTime(2026, 12, 2)),
        _bag('a', roast: DateTime(2026, 11, 1), added: DateTime(2026, 12, 2)),
      ];

      expect(_ids(oldestFirst(bags)), ['a', 'b', 'c']);
    });

    test('does not change the list it is given', () {
      final bags = [
        _bag('new', roast: DateTime(2026, 11, 28)),
        _bag('old', roast: DateTime(2026, 10, 3)),
      ];

      oldestFirst(bags);

      expect(_ids(bags), ['new', 'old']);
    });

    test('is empty for no bags', () {
      expect(oldestFirst([]), isEmpty);
    });
  });

  group('currentBag', () {
    final old = _bag('old', roast: DateTime(2026, 10, 3));
    final mid = _bag('mid', roast: DateTime(2026, 11, 10));
    final recent = _bag('new', roast: DateTime(2026, 11, 28));

    test('is null when there are no bags', () {
      expect(currentBag([], {}), isNull);
    });

    test('is the only bag when there is one', () {
      expect(currentBag([old], {})!.id, 'old');
    });

    test('is the oldest bag, however they are passed in', () {
      expect(currentBag([recent, old, mid], {})!.id, 'old');
    });

    test('stays on the oldest bag while it has beans left', () {
      expect(currentBag([old, recent], {'old': 249})!.id, 'old');
    });

    test('moves to the next oldest once the oldest is used up', () {
      expect(currentBag([old, mid, recent], {'old': 250})!.id, 'mid');
    });

    test('moves on when the oldest has been over-used', () {
      expect(currentBag([old, recent], {'old': 400})!.id, 'new');
    });

    test('skips every used-up bag', () {
      final used = <String, double>{'old': 250, 'mid': 250};
      expect(currentBag([old, mid, recent], used)!.id, 'new');
    });

    test('is null when every bag is used up', () {
      final used = <String, double>{'old': 250, 'mid': 250, 'new': 250};
      expect(currentBag([old, mid, recent], used), isNull);
    });

    test('ignores shots counted against other bags', () {
      expect(currentBag([old, recent], {'something-else': 999})!.id, 'old');
    });

    test(
      'a bag of unknown size is never used up, so it can always be current',
      () {
        final unknown = _bag(
          'unknown',
          roast: DateTime(2026, 9, 1),
          size: null,
        );

        expect(currentBag([unknown, old], {'unknown': 5000})!.id, 'unknown');
      },
    );

    test('an unsized newer bag is chosen once the older bag is used up', () {
      final unknown = _bag(
        'unknown',
        roast: DateTime(2026, 11, 28),
        size: null,
      );

      expect(currentBag([old, unknown], {'old': 250})!.id, 'unknown');
    });

    test('changes as shots are deleted: grams come back to the older bag', () {
      final shots = [_shot('1', bag: 'old', dose: 250)];
      expect(currentBag([old, recent], gramsUsedByBag(shots))!.id, 'new');

      expect(currentBag([old, recent], gramsUsedByBag(const []))!.id, 'old');
    });
  });

  group('allocateDose', () {
    final small = _bag('small', roast: DateTime(2026, 10, 3), size: 10);
    final big = _bag('big', roast: DateTime(2026, 11, 21), size: 250);
    final third = _bag('third', roast: DateTime(2026, 11, 28), size: 100);

    test('takes the whole dose from the oldest bag when it has enough', () {
      expect(allocateDose(18, [small.copyOf(size: 250), big], {}), const [
        BagShare(bagId: 'small', grams: 18),
      ]);
    });

    test('splits a dose bigger than the oldest bag across the next one', () {
      // The case that prompted this: 10 g left in the old bag, a 250 g bag
      // behind it, and an 18 g shot.
      expect(allocateDose(18, [small, big], {}), const [
        BagShare(bagId: 'small', grams: 10),
        BagShare(bagId: 'big', grams: 8),
      ]);
    });

    test('works however the bags are passed in', () {
      expect(allocateDose(18, [big, small], {}), const [
        BagShare(bagId: 'small', grams: 10),
        BagShare(bagId: 'big', grams: 8),
      ]);
    });

    test('takes only what is left, counting what other shots already used', () {
      expect(allocateDose(18, [small, big], {'small': 4, 'big': 100}), const [
        BagShare(bagId: 'small', grams: 6),
        BagShare(bagId: 'big', grams: 12),
      ]);
    });

    test('skips a bag that is already used up', () {
      expect(allocateDose(18, [small, big], {'small': 10}), const [
        BagShare(bagId: 'big', grams: 18),
      ]);
    });

    test('can run through three bags', () {
      final tiny = _bag('tiny', roast: DateTime(2026, 9, 1), size: 5);

      expect(allocateDose(18, [tiny, small, big], {}), const [
        BagShare(bagId: 'tiny', grams: 5),
        BagShare(bagId: 'small', grams: 10),
        BagShare(bagId: 'big', grams: 3),
      ]);
    });

    test('the shares always add up to the dose when the bags hold enough', () {
      final shares = allocateDose(18.5, [small, big, third], {});

      expect(shares.fold<double>(0, (sum, s) => sum + s.grams), 18.5);
    });

    test('counts only what the bags can give if they run out', () {
      expect(allocateDose(50, [small, third.copyOf(size: 20)], {}), const [
        BagShare(bagId: 'small', grams: 10),
        BagShare(bagId: 'third', grams: 20),
      ]);
    });

    test('is empty when every bag is used up', () {
      expect(
        allocateDose(18, [small, big], {'small': 10, 'big': 250}),
        isEmpty,
      );
    });

    test('is empty when there are no bags', () {
      expect(allocateDose(18, [], {}), isEmpty);
    });

    test('is empty for a dose of 0', () {
      expect(allocateDose(0, [small, big], {}), isEmpty);
    });

    test('a bag of unknown size takes everything still needed', () {
      final unknown = _bag('unknown', roast: DateTime(2026, 11, 1), size: null);

      expect(allocateDose(18, [small, unknown], {}), const [
        BagShare(bagId: 'small', grams: 10),
        BagShare(bagId: 'unknown', grams: 8),
      ]);
    });

    test('an unsized oldest bag takes the whole dose', () {
      final unknown = _bag('unknown', roast: DateTime(2026, 9, 1), size: null);

      expect(allocateDose(18, [unknown, big], {}), const [
        BagShare(bagId: 'unknown', grams: 18),
      ]);
    });

    test(
      'an edit works from a clean slate: leave the shot\'s own grams out',
      () {
        // The shot used 10 g of "small" and 8 g of "big". Editing it to 20 g:
        // with its own grams taken back out, nothing else is using either bag.
        expect(allocateDose(20, [small, big], {'small': 0, 'big': 0}), const [
          BagShare(bagId: 'small', grams: 10),
          BagShare(bagId: 'big', grams: 10),
        ]);
      },
    );

    test('does not change the bags or the usage it is given', () {
      final used = <String, double>{'small': 4};

      allocateDose(18, [small, big], used);

      expect(used, {'small': 4});
    });
  });

  group('lastUsedOn', () {
    final bag = _bag('a', added: DateTime(2026, 11, 1, 9));

    test('is the day of the most recent shot that used the bag', () {
      final shots = [
        _shot('1', bag: 'a', at: DateTime(2026, 11, 10, 8)),
        _shot('2', bag: 'a', at: DateTime(2026, 11, 20, 22, 30)),
        _shot('3', bag: 'a', at: DateTime(2026, 11, 15, 8)),
      ];

      expect(lastUsedOn(bag, shots), DateTime(2026, 11, 20));
    });

    test('counts a shot that only took part of its dose from the bag', () {
      final shots = [
        _shot(
          '1',
          shares: const [
            BagShare(bagId: 'a', grams: 10),
            BagShare(bagId: 'b', grams: 8),
          ],
          at: DateTime(2026, 11, 25, 8),
        ),
      ];

      expect(lastUsedOn(bag, shots), DateTime(2026, 11, 25));
    });

    test('ignores shots from other bags', () {
      final shots = [
        _shot('1', bag: 'a', at: DateTime(2026, 11, 10)),
        _shot('2', bag: 'other', at: DateTime(2026, 12, 1)),
      ];

      expect(lastUsedOn(bag, shots), DateTime(2026, 11, 10));
    });

    test('is the day the bag was added when no shot has used it', () {
      expect(
        lastUsedOn(bag, [_shot('1', bag: 'other')]),
        DateTime(2026, 11, 1),
      );
      expect(lastUsedOn(bag, []), DateTime(2026, 11, 1));
    });
  });

  group('removalDate', () {
    final bag = _bag('a', size: 100, added: DateTime(2026, 11, 1));
    final shots = [
      _shot('1', bag: 'a', dose: 100, at: DateTime(2026, 12, 10, 8)),
    ];

    test('is 30 days after the last shot, for a used-up bag', () {
      expect(removalDate(bag, 100, shots), DateTime(2027, 1, 9));
    });

    test('is null while the bag still has beans left', () {
      expect(removalDate(bag, 99, shots), isNull);
      expect(removalDate(bag, 0, const []), isNull);
    });

    test('is null for a bag of unknown size, which can never be used up', () {
      expect(removalDate(_bag('a', size: null), 5000, shots), isNull);
    });

    test('counts from the day added when a used-up bag has had no shots', () {
      final zero = _bag('z', size: 0, added: DateTime(2026, 11, 1));

      expect(removalDate(zero, 0, const []), DateTime(2026, 12, 1));
    });

    test('uses calendar days, so a clock change cannot move it', () {
      // 30 days after 1 March spans the US clock change on 8 March.
      final march = [
        _shot('1', bag: 'a', dose: 100, at: DateTime(2026, 3, 1, 23)),
      ];

      expect(removalDate(bag, 100, march), DateTime(2026, 3, 31));
    });

    test('can use another retention time', () {
      expect(
        removalDate(bag, 100, shots, retention: const Duration(days: 7)),
        DateTime(2026, 12, 17),
      );
    });

    test('goes back to null if the shot that used it up is deleted', () {
      expect(removalDate(bag, 100, shots), isNotNull);
      expect(removalDate(bag, 0, const []), isNull);
    });
  });

  group('expiredBagIds', () {
    final emptied = _bag('emptied', size: 100, added: DateTime(2026, 10, 1));
    final fresh = _bag('fresh', size: 250, added: DateTime(2026, 10, 1));
    final shots = [
      _shot('1', bag: 'emptied', dose: 100, at: DateTime(2026, 11, 1, 8)),
      _shot('2', bag: 'fresh', dose: 18, at: DateTime(2026, 11, 1, 9)),
    ];

    test('has a used-up bag once 30 days have passed since its last shot', () {
      expect(expiredBagIds([emptied, fresh], shots, DateTime(2026, 12, 1)), [
        'emptied',
      ]);
    });

    test('has nothing the day before', () {
      expect(
        expiredBagIds([emptied, fresh], shots, DateTime(2026, 11, 30, 23, 59)),
        isEmpty,
      );
    });

    test('includes a bag that is long overdue', () {
      expect(expiredBagIds([emptied], shots, DateTime(2027, 6, 1)), [
        'emptied',
      ]);
    });

    test('never includes a bag that still has beans left, however old', () {
      expect(expiredBagIds([fresh], shots, DateTime(2030)), isEmpty);
    });

    test('never includes a bag of unknown size', () {
      final unsized = _bag('unsized', size: null);

      expect(expiredBagIds([unsized], shots, DateTime(2030)), isEmpty);
    });

    test('has nothing once a shot that used a bag up is deleted', () {
      expect(expiredBagIds([emptied], const [], DateTime(2027)), isEmpty);
    });

    test('can use another retention time', () {
      expect(
        expiredBagIds(
          [emptied],
          shots,
          DateTime(2026, 11, 9),
          retention: const Duration(days: 7),
        ),
        ['emptied'],
      );
    });

    test('is empty for no bags', () {
      expect(expiredBagIds([], shots, DateTime(2030)), isEmpty);
    });
  });
}

extension on Bag {
  Bag copyOf({double? size}) => Bag(
    id: id,
    beanId: beanId,
    addedAt: addedAt,
    roastDate: roastDate,
    sizeG: size ?? sizeG,
  );
}
