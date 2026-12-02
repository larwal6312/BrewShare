import 'package:brewshare/features/brews/data/bag_shares_converter.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const converter = BagSharesConverter();

  group('toSql', () {
    test('writes an empty list as []', () {
      expect(converter.toSql(const []), '[]');
    });

    test('writes each share as bagId and grams', () {
      expect(
        converter.toSql(const [
          BagShare(bagId: 'a', grams: 10),
          BagShare(bagId: 'b', grams: 8.5),
        ]),
        '[{"bagId":"a","grams":10.0},{"bagId":"b","grams":8.5}]',
      );
    });
  });

  group('fromSql', () {
    test('reads what toSql wrote', () {
      const shares = [
        BagShare(bagId: 'a', grams: 10),
        BagShare(bagId: 'b', grams: 8.5),
      ];

      expect(converter.fromSql(converter.toSql(shares)), shares);
    });

    test('reads an empty list', () {
      expect(converter.fromSql('[]'), isEmpty);
    });

    test('reads whole-number grams written without a decimal', () {
      expect(converter.fromSql('[{"bagId":"a","grams":18}]'), const [
        BagShare(bagId: 'a', grams: 18),
      ]);
    });

    test('reads what the upgrade wrote: the dose as SQL text', () {
      expect(converter.fromSql('[{"bagId":"abc-123","grams":17.5}]'), const [
        BagShare(bagId: 'abc-123', grams: 17.5),
      ]);
    });

    test('skips entries that are not a bag and a number', () {
      expect(
        converter.fromSql(
          '[{"bagId":"a","grams":5},{"bagId":1,"grams":5},{"bagId":"b"},"x",null]',
        ),
        const [BagShare(bagId: 'a', grams: 5)],
      );
    });

    test('a damaged value gives no shares instead of failing', () {
      expect(converter.fromSql('not json'), isEmpty);
      expect(converter.fromSql('{"bagId":"a"}'), isEmpty);
      expect(converter.fromSql(''), isEmpty);
    });
  });
}
