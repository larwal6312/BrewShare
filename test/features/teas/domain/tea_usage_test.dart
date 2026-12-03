import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/domain/tea_usage.dart';
import 'package:flutter_test/flutter_test.dart';

const _dhp = Tea(id: 'dhp', name: 'Da Hong Pao');
const _sencha = Tea(id: 'sencha', name: 'Sencha');

Brew _brew(String id, int day, {String? teaId}) => Brew(
  id: id,
  brewedAt: DateTime(2026, 12, day, 8),
  doseG: 2.5,
  details: const TeaDetails(waterG: 250),
  teaId: teaId,
);

void main() {
  group('lastUsedTeaId', () {
    test('is null with no brews', () {
      expect(lastUsedTeaId(const [], const [_dhp]), isNull);
    });

    test('is null when no brew has a tea', () {
      expect(lastUsedTeaId([_brew('a', 1)], const [_dhp]), isNull);
    });

    test('is the tea of the newest brew that has one, in any order', () {
      final brews = [
        _brew('b', 2, teaId: 'sencha'),
        _brew('c', 3),
        _brew('a', 1, teaId: 'dhp'),
      ];
      expect(lastUsedTeaId(brews, const [_dhp, _sencha]), 'sencha');
    });

    test('skips a tea that has been deleted', () {
      final brews = [_brew('a', 1, teaId: 'dhp'), _brew('b', 2, teaId: 'gone')];
      expect(lastUsedTeaId(brews, const [_dhp]), 'dhp');
    });

    test('is null when every used tea is gone', () {
      expect(lastUsedTeaId([_brew('a', 1, teaId: 'gone')], const []), isNull);
    });
  });
}
