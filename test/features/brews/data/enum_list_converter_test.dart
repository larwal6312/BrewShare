import 'package:brewshare/features/brews/data/enum_list_converter.dart';
import 'package:flutter_test/flutter_test.dart';

enum _Fruit { apple, pear, plum }

void main() {
  const converter = EnumListConverter(_Fruit.values);

  group('toSql', () {
    test('writes names in order', () {
      expect(
        converter.toSql(const [_Fruit.plum, _Fruit.apple]),
        '["plum","apple"]',
      );
    });

    test('writes an empty list as []', () {
      expect(converter.toSql(const []), '[]');
    });
  });

  group('fromSql', () {
    test('reads names back in order', () {
      expect(converter.fromSql('["pear","apple"]'), [
        _Fruit.pear,
        _Fruit.apple,
      ]);
    });

    test('reads [] as empty', () {
      expect(converter.fromSql('[]'), isEmpty);
    });

    test('skips names it does not know', () {
      expect(converter.fromSql('["apple","mango","plum"]'), [
        _Fruit.apple,
        _Fruit.plum,
      ]);
    });

    test('drops repeats, keeping the first', () {
      expect(converter.fromSql('["plum","apple","plum"]'), [
        _Fruit.plum,
        _Fruit.apple,
      ]);
    });

    test('skips items that are not text', () {
      expect(converter.fromSql('["pear",3,null,"plum"]'), [
        _Fruit.pear,
        _Fruit.plum,
      ]);
    });

    test('reads anything but a JSON list as empty', () {
      expect(converter.fromSql('not json'), isEmpty);
      expect(converter.fromSql('{"apple":1}'), isEmpty);
      expect(converter.fromSql('"apple"'), isEmpty);
      expect(converter.fromSql(''), isEmpty);
    });
  });
}
