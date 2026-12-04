import 'package:brewshare/features/brews/data/steeps_converter.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const converter = SteepsConverter();

  test('writes each steep in order, with a note only when there is one', () {
    expect(
      converter.toSql(const [
        Steep(seconds: 20),
        Steep(seconds: 25, note: 'sweeter'),
      ]),
      '[{"s":20},{"s":25,"note":"sweeter"}]',
    );
  });

  test('writes no steeps as []', () {
    expect(converter.toSql(const []), '[]');
  });

  test('reads what it wrote', () {
    const steeps = [
      Steep(seconds: 10),
      Steep(seconds: 15, note: 'floral, "bright"'),
      Steep(seconds: 600, note: ''),
    ];
    expect(converter.fromSql(converter.toSql(steeps)), steeps);
  });

  test('reads [] as no steeps', () {
    expect(converter.fromSql('[]'), isEmpty);
  });

  test('skips steeps without a whole number of seconds above zero', () {
    expect(
      converter.fromSql(
        '[{"s":0},{"s":-5},{"s":12.5},{"s":"20"},{},{"note":"x"},{"s":30}]',
      ),
      const [Steep(seconds: 30)],
    );
  });

  test('skips entries that are not steeps', () {
    expect(converter.fromSql('[20, "x", null, [1], {"s":20}]'), const [
      Steep(seconds: 20),
    ]);
  });

  test('ignores a note that is not text', () {
    expect(converter.fromSql('[{"s":20,"note":5}]'), const [
      Steep(seconds: 20),
    ]);
  });

  test('damaged or odd text reads as no steeps, never an error', () {
    expect(converter.fromSql('not json'), isEmpty);
    expect(converter.fromSql('{"s":20}'), isEmpty);
    expect(converter.fromSql(''), isEmpty);
  });
}
