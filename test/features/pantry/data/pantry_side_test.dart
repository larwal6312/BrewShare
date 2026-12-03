import 'dart:async';

import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_pantry_side_store.dart';

/// A store whose load waits until [loaded] is completed.
class _SlowStore extends FakePantrySideStore {
  _SlowStore(super.saved);

  final loaded = Completer<void>();

  @override
  Future<DrinkKind?> load() async {
    await loaded.future;
    return saved;
  }
}

class _FailingStore implements PantrySideStore {
  @override
  Future<DrinkKind?> load() => Future.error(StateError('disk'));

  @override
  Future<void> save(DrinkKind side) => Future.error(StateError('disk'));
}

ProviderContainer _container(PantrySideStore store) {
  final container = ProviderContainer(
    overrides: [pantrySideStoreProvider.overrideWithValue(store)],
  );
  addTearDown(container.dispose);
  container.listen(pantrySideProvider, (_, _) {});
  return container;
}

void main() {
  group('PrefsPantrySideStore', () {
    const store = PrefsPantrySideStore();

    test('nothing saved reads as null', () async {
      SharedPreferences.setMockInitialValues({});

      expect(await store.load(), isNull);
    });

    test('reads back what it saved', () async {
      SharedPreferences.setMockInitialValues({});

      await store.save(DrinkKind.tea);
      expect(await store.load(), DrinkKind.tea);

      await store.save(DrinkKind.coffee);
      expect(await store.load(), DrinkKind.coffee);
    });

    test('saves the side by its name', () async {
      SharedPreferences.setMockInitialValues({});

      await store.save(DrinkKind.tea);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('pantry_side'), 'tea');
    });

    test('an unknown name reads as null', () async {
      SharedPreferences.setMockInitialValues({'pantry_side': 'cocoa'});

      expect(await store.load(), isNull);
    });

    test('a value of the wrong type reads as null', () async {
      SharedPreferences.setMockInitialValues({'pantry_side': 3});

      expect(await store.load(), isNull);
    });
  });

  group('pantrySideProvider', () {
    test('starts on coffee when nothing was saved', () async {
      final container = _container(FakePantrySideStore());
      await pumpEventQueue();

      expect(container.read(pantrySideProvider), DrinkKind.coffee);
    });

    test('opens on the side saved last time', () async {
      final container = _container(FakePantrySideStore(DrinkKind.tea));
      expect(container.read(pantrySideProvider), DrinkKind.coffee);

      await pumpEventQueue();

      expect(container.read(pantrySideProvider), DrinkKind.tea);
    });

    test('show switches side and saves it', () async {
      final store = FakePantrySideStore();
      final container = _container(store);
      await pumpEventQueue();

      await container.read(pantrySideProvider.notifier).show(DrinkKind.tea);

      expect(container.read(pantrySideProvider), DrinkKind.tea);
      expect(store.saves, [DrinkKind.tea]);
    });

    test('a pick made while loading is not undone by the load', () async {
      final store = _SlowStore(DrinkKind.coffee);
      final container = _container(store);

      await container.read(pantrySideProvider.notifier).show(DrinkKind.tea);
      store.loaded.complete();
      await pumpEventQueue();

      expect(container.read(pantrySideProvider), DrinkKind.tea);
    });

    test(
      'a store that fails leaves coffee, and switching still works',
      () async {
        final container = _container(_FailingStore());
        await pumpEventQueue();
        expect(container.read(pantrySideProvider), DrinkKind.coffee);

        await container.read(pantrySideProvider.notifier).show(DrinkKind.tea);

        expect(container.read(pantrySideProvider), DrinkKind.tea);
      },
    );
  });
}
