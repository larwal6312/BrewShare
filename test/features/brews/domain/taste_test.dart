import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Taste', () {
    test('has the four options in display order', () {
      expect(Taste.values, [
        Taste.sour,
        Taste.balanced,
        Taste.bitter,
        Taste.weak,
      ]);
    });

    test('labels are human readable', () {
      expect(Taste.sour.label, 'Sour');
      expect(Taste.balanced.label, 'Balanced');
      expect(Taste.bitter.label, 'Bitter');
      expect(Taste.weak.label, 'Weak');
    });
  });
}
