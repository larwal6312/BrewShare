import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/domain/bean_usage.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:flutter_test/flutter_test.dart';

Brew _shot(String id, {String? bean, double dose = 18, DateTime? at}) => Brew(
  id: id,
  brewedAt: at ?? DateTime(2026, 12, 1, 8),
  doseG: dose,
  details: EspressoDetails(yieldG: 36),
  beanId: bean,
);

void main() {
  group('lastUsedBeanId', () {
    const guji = Bean(id: 'guji', name: 'Guji');
    const kenya = Bean(id: 'kenya', name: 'Kenya');

    test('is null with no shots', () {
      expect(lastUsedBeanId([], [guji]), isNull);
    });

    test('is null when no shot has a bean', () {
      expect(lastUsedBeanId([_shot('1')], [guji]), isNull);
    });

    test('is the bean of the most recent shot', () {
      final shots = [
        _shot('old', bean: 'guji', at: DateTime(2026, 11, 28)),
        _shot('new', bean: 'kenya', at: DateTime(2026, 12, 1)),
        _shot('mid', bean: 'guji', at: DateTime(2026, 11, 30)),
      ];

      expect(lastUsedBeanId(shots, [guji, kenya]), 'kenya');
    });

    test('skips newer shots that have no bean', () {
      final shots = [
        _shot('with', bean: 'guji', at: DateTime(2026, 11, 30)),
        _shot('without', at: DateTime(2026, 12, 1)),
      ];

      expect(lastUsedBeanId(shots, [guji]), 'guji');
    });

    test('skips a bean that no longer exists', () {
      final shots = [
        _shot('old', bean: 'guji', at: DateTime(2026, 11, 28)),
        _shot('new', bean: 'gone', at: DateTime(2026, 12, 1)),
      ];

      expect(lastUsedBeanId(shots, [guji]), 'guji');
    });

    test('is null when the only bean used was deleted', () {
      expect(lastUsedBeanId([_shot('1', bean: 'gone')], [guji]), isNull);
    });
  });
}
