import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RoastLevel', () {
    test('has light, medium and dark in order', () {
      expect(RoastLevel.values, [
        RoastLevel.light,
        RoastLevel.medium,
        RoastLevel.dark,
      ]);
    });

    test('labels are human readable', () {
      expect(RoastLevel.light.label, 'Light');
      expect(RoastLevel.medium.label, 'Medium');
      expect(RoastLevel.dark.label, 'Dark');
    });
  });

  group('Bean', () {
    test('only id and name are required', () {
      const bean = Bean(id: 'a', name: 'Guji');

      expect(bean.roaster, isNull);
      expect(bean.origin, isNull);
      expect(bean.roastLevel, isNull);
    });

    test('stores every field', () {
      const bean = Bean(
        id: 'a',
        name: 'Guji Natural',
        roaster: 'Onyx',
        origin: 'Ethiopia',
        roastLevel: RoastLevel.light,
      );

      expect(bean.id, 'a');
      expect(bean.name, 'Guji Natural');
      expect(bean.roaster, 'Onyx');
      expect(bean.origin, 'Ethiopia');
      expect(bean.roastLevel, RoastLevel.light);
    });

    group('equality', () {
      const base = Bean(
        id: 'a',
        name: 'Guji',
        roaster: 'Onyx',
        origin: 'Ethiopia',
        roastLevel: RoastLevel.light,
      );

      test('equal when all fields match', () {
        const same = Bean(
          id: 'a',
          name: 'Guji',
          roaster: 'Onyx',
          origin: 'Ethiopia',
          roastLevel: RoastLevel.light,
        );
        expect(base, same);
        expect(base.hashCode, same.hashCode);
      });

      test('not equal when any field differs', () {
        Bean change({
          String? id,
          String? name,
          String? roaster,
          String? origin,
          RoastLevel? level,
        }) => Bean(
          id: id ?? base.id,
          name: name ?? base.name,
          roaster: roaster ?? base.roaster,
          origin: origin ?? base.origin,
          roastLevel: level ?? base.roastLevel,
        );

        expect(base, isNot(change(id: 'b')));
        expect(base, isNot(change(name: 'Other')));
        expect(base, isNot(change(roaster: 'Other')));
        expect(base, isNot(change(origin: 'Other')));
        expect(base, isNot(change(level: RoastLevel.dark)));
      });

      test('is not equal to a different type', () {
        // ignore: unrelated_type_equality_checks
        expect(base == 'a', isFalse);
      });
    });

    test('toString names the bean', () {
      expect(const Bean(id: 'a', name: 'Guji').toString(), 'Bean(a, Guji)');
    });
  });
}
