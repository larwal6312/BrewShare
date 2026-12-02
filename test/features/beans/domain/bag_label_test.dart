import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bag_label.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the roast date when known', () {
    final bag = Bag(
      id: 'g',
      beanId: 'b',
      addedAt: DateTime(2026, 12, 1, 9),
      roastDate: DateTime(2026, 11, 21),
    );

    expect(bagLabel(bag), 'Roasted Nov 21, 2026');
  });

  test('falls back to the day the bag was added, without the time', () {
    final bag = Bag(
      id: 'g',
      beanId: 'b',
      addedAt: DateTime(2026, 12, 1, 23, 59),
    );

    expect(bagLabel(bag), 'Added Dec 1, 2026');
  });

  test('does not mention the size or anything else', () {
    final bag = Bag(
      id: 'g',
      beanId: 'b',
      addedAt: DateTime(2026, 12, 1),
      roastDate: DateTime(2026, 11, 21),
      sizeG: 250,
    );

    expect(bagLabel(bag), isNot(contains('250')));
  });
}
