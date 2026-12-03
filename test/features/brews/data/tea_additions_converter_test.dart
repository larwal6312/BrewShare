import 'package:brewshare/features/brews/data/tea_additions_converter.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const converter = TeaAdditionsConverter();

  test('writes addition names in order', () {
    expect(
      converter.toSql(const [TeaAddition.milk, TeaAddition.honey]),
      '["milk","honey"]',
    );
  });

  test('writes no additions as []', () {
    expect(converter.toSql(const []), '[]');
  });

  test('reads what it wrote, for every addition', () {
    expect(
      converter.fromSql(converter.toSql(TeaAddition.values)),
      TeaAddition.values,
    );
  });

  test('skips unknown names and repeats', () {
    expect(converter.fromSql('["lemon","cream","lemon","sugar"]'), [
      TeaAddition.lemon,
      TeaAddition.sugar,
    ]);
  });

  test('reads broken text as no additions', () {
    expect(converter.fromSql('not json'), isEmpty);
    expect(converter.fromSql('{"milk":1}'), isEmpty);
  });
}
