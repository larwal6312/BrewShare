import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:flutter_test/flutter_test.dart';

const _full = Tea(
  id: 'a',
  name: 'Da Hong Pao',
  type: TeaType.oolong,
  vendor: 'Yunnan Sourcing',
  origin: 'Wuyi, China',
  harvestYear: 2025,
);

void main() {
  group('TeaType', () {
    test('the types, in order', () {
      expect(TeaType.values, [
        TeaType.green,
        TeaType.white,
        TeaType.oolong,
        TeaType.black,
        TeaType.puerh,
        TeaType.herbal,
      ]);
    });

    test('labels shown in the UI', () {
      expect(TeaType.green.label, 'Green');
      expect(TeaType.white.label, 'White');
      expect(TeaType.oolong.label, 'Oolong');
      expect(TeaType.black.label, 'Black');
      expect(TeaType.puerh.label, 'Puerh');
      expect(TeaType.herbal.label, 'Herbal');
    });

    test('stored names never change (the database keeps them)', () {
      expect(TeaType.values.map((t) => t.name), [
        'green',
        'white',
        'oolong',
        'black',
        'puerh',
        'herbal',
      ]);
    });
  });

  group('Tea', () {
    test('only id and name are required', () {
      const tea = Tea(id: 'a', name: 'Sencha');

      expect(tea.type, isNull);
      expect(tea.vendor, isNull);
      expect(tea.origin, isNull);
      expect(tea.harvestYear, isNull);
    });

    test('stores every field', () {
      expect(_full.id, 'a');
      expect(_full.name, 'Da Hong Pao');
      expect(_full.type, TeaType.oolong);
      expect(_full.vendor, 'Yunnan Sourcing');
      expect(_full.origin, 'Wuyi, China');
      expect(_full.harvestYear, 2025);
    });

    group('equality', () {
      test('equal when all fields match', () {
        const same = Tea(
          id: 'a',
          name: 'Da Hong Pao',
          type: TeaType.oolong,
          vendor: 'Yunnan Sourcing',
          origin: 'Wuyi, China',
          harvestYear: 2025,
        );

        expect(same, _full);
        expect(same.hashCode, _full.hashCode);
      });

      test('differs when any one field differs', () {
        final others = [
          _full.copyWith(id: 'b'),
          _full.copyWith(name: 'Tieguanyin'),
          _full.copyWith(type: TeaType.black),
          _full.copyWith(vendor: 'Mei Leaf'),
          _full.copyWith(origin: 'Anxi, China'),
          _full.copyWith(harvestYear: 2024),
          const Tea(id: 'a', name: 'Da Hong Pao'),
        ];

        for (final other in others) {
          expect(other, isNot(_full), reason: '$other');
        }
      });

      test('is not equal to something that is not a tea', () {
        expect(_full == Object(), isFalse);
      });
    });

    group('copyWith', () {
      test('replaces only the given fields', () {
        final copy = _full.copyWith(name: 'Rou Gui', harvestYear: 2026);

        expect(copy.name, 'Rou Gui');
        expect(copy.harvestYear, 2026);
        expect(copy.id, 'a');
        expect(copy.type, TeaType.oolong);
        expect(copy.vendor, 'Yunnan Sourcing');
        expect(copy.origin, 'Wuyi, China');
      });

      test('with nothing given is an equal copy', () {
        expect(_full.copyWith(), _full);
      });

      test('can fill in a field that was empty', () {
        const bare = Tea(id: 'a', name: 'Sencha');

        expect(bare.copyWith(type: TeaType.green).type, TeaType.green);
      });
    });

    test('toString names the tea', () {
      expect(_full.toString(), 'Tea(a, Da Hong Pao)');
    });
  });
}
