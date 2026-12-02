import 'package:brewshare/features/brews/data/flavor_tags_converter.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const converter = FlavorTagsConverter();

  group('toSql', () {
    test('writes an empty list as []', () {
      expect(converter.toSql(const []), '[]');
    });

    test('writes tag names in order', () {
      expect(
        converter.toSql(const [FlavorTag.citrus, FlavorTag.stoneFruit]),
        '["citrus","stoneFruit"]',
      );
    });
  });

  group('fromSql', () {
    test('reads what toSql wrote, for every tag', () {
      expect(
        converter.fromSql(converter.toSql(FlavorTag.values)),
        FlavorTag.values,
      );
    });

    test('keeps the order', () {
      expect(converter.fromSql('["honey","citrus"]'), [
        FlavorTag.honey,
        FlavorTag.citrus,
      ]);
    });

    test('skips names that are not tags any more', () {
      expect(converter.fromSql('["citrus","bubblegum","honey"]'), [
        FlavorTag.citrus,
        FlavorTag.honey,
      ]);
    });

    test('skips entries that are not text', () {
      expect(converter.fromSql('["citrus",5,null,{"a":1}]'), [
        FlavorTag.citrus,
      ]);
    });

    test('drops repeats', () {
      expect(converter.fromSql('["citrus","honey","citrus"]'), [
        FlavorTag.citrus,
        FlavorTag.honey,
      ]);
    });

    test('damaged or wrong-shaped data reads as no tags', () {
      expect(converter.fromSql('{oops'), isEmpty);
      expect(converter.fromSql('{"a":1}'), isEmpty);
      expect(converter.fromSql('"citrus"'), isEmpty);
      expect(converter.fromSql(''), isEmpty);
    });
  });
}
