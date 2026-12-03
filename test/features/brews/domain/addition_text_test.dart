import 'package:brewshare/features/brews/domain/addition_text.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('additionsPhrase', () {
    test('is empty when nothing was added', () {
      expect(additionsPhrase(const []), '');
    });

    test('names a single addition', () {
      expect(additionsPhrase(const [TeaAddition.milk]), 'with milk');
    });

    test('joins two with "and"', () {
      expect(
        additionsPhrase(const [TeaAddition.milk, TeaAddition.honey]),
        'with milk and honey',
      );
    });

    test('lists more with commas and a final "and"', () {
      expect(
        additionsPhrase(const [
          TeaAddition.milk,
          TeaAddition.honey,
          TeaAddition.lemon,
          TeaAddition.sugar,
        ]),
        'with milk, honey, lemon and sugar',
      );
    });

    test('keeps the order given', () {
      expect(
        additionsPhrase(const [TeaAddition.sugar, TeaAddition.lemon]),
        'with sugar and lemon',
      );
    });
  });

  group('additionsList', () {
    test('is empty when nothing was added', () {
      expect(additionsList(const []), '');
    });

    test('capitalises only the first', () {
      expect(additionsList(const [TeaAddition.lemon]), 'Lemon');
      expect(
        additionsList(const [TeaAddition.milk, TeaAddition.honey]),
        'Milk, honey',
      );
    });
  });
}
