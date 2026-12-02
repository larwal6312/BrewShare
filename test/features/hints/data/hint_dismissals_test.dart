import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/hints/data/hint_dismissals.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';

class FakeStore implements HintDismissalStore {
  FakeStore([Map<String, String>? initial]) : saved = {...?initial};
  Map<String, String> saved;
  bool failLoad = false;
  bool failSave = false;

  @override
  Future<Map<String, String>> load() async {
    if (failLoad) throw StateError('no');
    return {...saved};
  }

  @override
  Future<void> save(Map<String, String> d) async {
    if (failSave) throw StateError('no');
    saved = {...d};
  }
}

Brew shot(String id, int day, Taste? taste, {String? bean = 'guji'}) => Brew(
  id: id,
  brewedAt: DateTime(2026, 12, day, 8),
  doseG: 18,
  details: EspressoDetails(yieldG: 36),
  beanId: bean,
  taste: taste,
);

void main() {
  group('PrefsHintDismissalStore', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('starts empty', () async {
      expect(await const PrefsHintDismissalStore().load(), isEmpty);
    });

    test('what is saved comes back', () async {
      const store = PrefsHintDismissalStore();

      await store.save({'guji': 's1', 'kenya': 's9'});

      expect(await store.load(), {'guji': 's1', 'kenya': 's9'});
    });

    test('saving again replaces the old choices', () async {
      const store = PrefsHintDismissalStore();
      await store.save({'guji': 's1'});

      await store.save({'kenya': 's2'});

      expect(await store.load(), {'kenya': 's2'});
    });

    test('damaged data reads as nothing hidden', () async {
      SharedPreferences.setMockInitialValues({'hint_dismissals': '{oops'});
      expect(await const PrefsHintDismissalStore().load(), isEmpty);

      SharedPreferences.setMockInitialValues({'hint_dismissals': '[1,2]'});
      expect(await const PrefsHintDismissalStore().load(), isEmpty);
    });

    test('entries that are not text are skipped', () async {
      SharedPreferences.setMockInitialValues({
        'hint_dismissals': '{"guji":"s1","bad":5}',
      });

      expect(await const PrefsHintDismissalStore().load(), {'guji': 's1'});
    });
  });

  group('HintDismissals', () {
    late FakeStore store;
    late ProviderContainer container;

    ProviderContainer make(FakeStore s, List<Brew> shots) {
      final c = ProviderContainer(
        overrides: [
          hintDismissalStoreProvider.overrideWithValue(s),
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository(shots)),
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('starts with nothing hidden', () async {
      store = FakeStore();
      container = make(store, []);

      expect(container.read(hintDismissalsProvider), isEmpty);
    });

    test('loads what was saved last time', () async {
      store = FakeStore({'guji': 's1'});
      container = make(store, []);
      container.listen(hintDismissalsProvider, (_, _) {});

      await settle();

      expect(container.read(hintDismissalsProvider), {'guji': 's1'});
    });

    test('dismiss hides it and saves it', () async {
      store = FakeStore();
      container = make(store, []);
      container.listen(hintDismissalsProvider, (_, _) {});
      await settle();

      await container
          .read(hintDismissalsProvider.notifier)
          .dismiss('guji', 's2');

      expect(container.read(hintDismissalsProvider), {'guji': 's2'});
      expect(store.saved, {'guji': 's2'});
    });

    test('a newer dismissal for a bean replaces the older one', () async {
      store = FakeStore({'guji': 's1'});
      container = make(store, []);
      container.listen(hintDismissalsProvider, (_, _) {});
      await settle();

      await container
          .read(hintDismissalsProvider.notifier)
          .dismiss('guji', 's5');

      expect(store.saved, {'guji': 's5'});
    });

    test('a dismissal made while loading is not lost', () async {
      store = FakeStore({'kenya': 's1'});
      container = make(store, []);
      container.listen(hintDismissalsProvider, (_, _) {});

      await container
          .read(hintDismissalsProvider.notifier)
          .dismiss('guji', 's2');
      await settle();

      expect(container.read(hintDismissalsProvider), {
        'kenya': 's1',
        'guji': 's2',
      });
    });

    test('a failing load or save does not break it', () async {
      store = FakeStore()
        ..failLoad = true
        ..failSave = true;
      container = make(store, []);
      container.listen(hintDismissalsProvider, (_, _) {});
      await settle();

      await container
          .read(hintDismissalsProvider.notifier)
          .dismiss('guji', 's2');

      expect(container.read(hintDismissalsProvider), {'guji': 's2'});
    });
  });

  group('hint providers', () {
    ProviderContainer make(List<Brew> shots, [FakeStore? store]) {
      final c = ProviderContainer(
        overrides: [
          hintDismissalStoreProvider.overrideWithValue(store ?? FakeStore()),
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository(shots)),
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
        ],
      );
      addTearDown(c.dispose);
      c.listen(brewsProvider, (_, _) {});
      c.listen(hintDismissalsProvider, (_, _) {});
      return c;
    }

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('only the bean\'s own shots are used', () async {
      final c = make([
        shot('a', 1, Taste.sour),
        shot('b', 2, Taste.bitter, bean: 'kenya'),
      ]);
      await settle();

      expect(c.read(rawDialInHintProvider('guji'))!.taste, Taste.sour);
      expect(c.read(rawDialInHintProvider('kenya'))!.taste, Taste.bitter);
    });

    test('no hint for a bean with no tasted shots', () async {
      final c = make([shot('a', 1, null)]);
      await settle();

      expect(c.read(rawDialInHintProvider('guji')), isNull);
      expect(c.read(rawDialInHintProvider('nobean')), isNull);
    });

    test('a dismissed hint is hidden but the raw one stays', () async {
      final c = make([shot('a', 1, Taste.sour)]);
      await settle();
      expect(c.read(dialInHintProvider('guji')), isNotNull);

      await c.read(hintDismissalsProvider.notifier).dismiss('guji', 'a');

      expect(c.read(dialInHintProvider('guji')), isNull);
      expect(c.read(rawDialInHintProvider('guji')), isNotNull);
    });

    test('dismissing one bean leaves the others', () async {
      final c = make([
        shot('a', 1, Taste.sour),
        shot('b', 2, Taste.sour, bean: 'kenya'),
      ]);
      await settle();

      await c.read(hintDismissalsProvider.notifier).dismiss('guji', 'a');

      expect(c.read(dialInHintProvider('kenya')), isNotNull);
    });

    test(
      'a hint hidden for an older shot comes back with a newer one',
      () async {
        final c = make([
          shot('a', 1, Taste.sour),
          shot('b', 2, Taste.sour),
        ], FakeStore({'guji': 'a'}));
        await settle();
        await settle();

        expect(c.read(dialInHintProvider('guji')), isNotNull);
        expect(c.read(dialInHintProvider('guji'))!.forBrewId, 'b');
      },
    );
  });
}
