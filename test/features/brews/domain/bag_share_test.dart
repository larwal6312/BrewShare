import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stores the bag and the grams', () {
    const share = BagShare(bagId: 'g1', grams: 10.5);

    expect(share.bagId, 'g1');
    expect(share.grams, 10.5);
  });

  group('equality', () {
    const base = BagShare(bagId: 'g1', grams: 10);

    test('equal when both fields match', () {
      const same = BagShare(bagId: 'g1', grams: 10);
      expect(base, same);
      expect(base.hashCode, same.hashCode);
    });

    test('not equal when either field differs', () {
      expect(base, isNot(const BagShare(bagId: 'g2', grams: 10)));
      expect(base, isNot(const BagShare(bagId: 'g1', grams: 11)));
    });

    test('is not equal to a different type', () {
      // ignore: unrelated_type_equality_checks
      expect(base == 'g1', isFalse);
    });
  });

  test('toString names the bag and grams', () {
    expect(
      const BagShare(bagId: 'g1', grams: 8).toString(),
      'BagShare(g1, 8.0g)',
    );
  });
}
