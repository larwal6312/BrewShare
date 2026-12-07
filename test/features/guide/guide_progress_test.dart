import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/guide/data/guide_progress.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';
import '../../helpers/fake_guide_store.dart';
import '../../helpers/fake_tea_repository.dart';

ProviderContainer _container({
  FakeGuideStore? store,
  FakeBeanRepository? beans,
}) {
  final container = ProviderContainer(
    overrides: [
      guideStoreProvider.overrideWithValue(store ?? FakeGuideStore()),
      brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
      beanRepositoryProvider.overrideWithValue(beans ?? FakeBeanRepository()),
      teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Lets the stores and the lists load.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

class _ThrowingStore implements GuideStore {
  @override
  Future<Set<String>> load() => throw StateError('no storage');

  @override
  Future<void> save(Set<String> seen) => throw StateError('no storage');
}

void main() {
  group('GuideProgress', () {
    test('starts unloaded, with nothing seen', () {
      final c = _container();

      final state = c.read(guideProgressProvider);
      expect(state.loaded, isFalse);
      expect(state.seen, isEmpty);
    });

    test('loads what was saved', () async {
      final c = _container(store: FakeGuideStore({GuideStep.welcome}));
      c.listen(guideProgressProvider, (_, _) {});
      await _settle();

      final state = c.read(guideProgressProvider);
      expect(state.loaded, isTrue);
      expect(state.hasSeen(GuideStep.welcome), isTrue);
      expect(state.hasSeen(GuideStep.logTip), isFalse);
    });

    test('markSeen records a step and saves it', () async {
      final store = FakeGuideStore();
      final c = _container(store: store);
      c.listen(guideProgressProvider, (_, _) {});
      await _settle();

      await c.read(guideProgressProvider.notifier).markSeen(GuideStep.logTip);

      expect(c.read(guideProgressProvider).hasSeen(GuideStep.logTip), isTrue);
      expect(store.saved, {GuideStep.logTip});
    });

    test('markSeen keeps what was saved before', () async {
      final store = FakeGuideStore({GuideStep.welcome});
      final c = _container(store: store);
      c.listen(guideProgressProvider, (_, _) {});
      await _settle();

      await c.read(guideProgressProvider.notifier).markSeen(GuideStep.logTip);

      expect(store.saved, {GuideStep.welcome, GuideStep.logTip});
    });

    test(
      'a step marked before loading finishes is kept and saved after',
      () async {
        final store = FakeGuideStore({GuideStep.welcome});
        final c = _container(store: store);
        c.listen(guideProgressProvider, (_, _) {});

        // Straight away, before the store has answered.
        final done = c
            .read(guideProgressProvider.notifier)
            .markSeen(GuideStep.diaryTip);
        await done;

        expect(store.saved, {GuideStep.welcome, GuideStep.diaryTip});
        expect(c.read(guideProgressProvider).loaded, isTrue);
      },
    );

    test('markAllSeen marks every step', () async {
      final store = FakeGuideStore();
      final c = _container(store: store);
      c.listen(guideProgressProvider, (_, _) {});
      await _settle();

      await c.read(guideProgressProvider.notifier).markAllSeen();

      expect(store.saved, GuideStep.all);
    });

    test('a store that cannot be read counts as nothing seen', () async {
      final c = ProviderContainer(
        overrides: [guideStoreProvider.overrideWithValue(_ThrowingStore())],
      );
      addTearDown(c.dispose);
      c.listen(guideProgressProvider, (_, _) {});
      await _settle();

      final state = c.read(guideProgressProvider);
      expect(state.loaded, isTrue);
      expect(state.seen, isEmpty);
    });

    test(
      'a store that cannot be written still counts the step this session',
      () async {
        final c = ProviderContainer(
          overrides: [guideStoreProvider.overrideWithValue(_ThrowingStore())],
        );
        addTearDown(c.dispose);
        c.listen(guideProgressProvider, (_, _) {});
        await _settle();

        await c
            .read(guideProgressProvider.notifier)
            .markSeen(GuideStep.welcome);

        expect(
          c.read(guideProgressProvider).hasSeen(GuideStep.welcome),
          isTrue,
        );
      },
    );
  });

  group('PrefsGuideStore', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('nothing saved reads as nothing seen', () async {
      expect(await const PrefsGuideStore().load(), isEmpty);
    });

    test('saves and loads steps', () async {
      await const PrefsGuideStore().save({GuideStep.logTip, GuideStep.welcome});

      expect(await const PrefsGuideStore().load(), {
        GuideStep.logTip,
        GuideStep.welcome,
      });
    });
  });

  group('welcomeDecisionProvider', () {
    Future<WelcomeDecision> decide(ProviderContainer c) async {
      c.listen(welcomeDecisionProvider, (_, _) {});
      // The guide and the three lists load a turn or two apart.
      for (var i = 0; i < 20; i++) {
        await _settle();
        if (c.read(welcomeDecisionProvider) != WelcomeDecision.undecided) break;
      }
      return c.read(welcomeDecisionProvider);
    }

    test('is undecided until the guide has loaded', () {
      final c = _container();
      c.listen(welcomeDecisionProvider, (_, _) {});

      expect(c.read(welcomeDecisionProvider), WelcomeDecision.undecided);
    });

    test('shows the welcome on a first open with no data', () async {
      expect(await decide(_container()), WelcomeDecision.show);
    });

    test('does not show it again once seen', () async {
      final c = _container(store: FakeGuideStore({GuideStep.welcome}));

      expect(await decide(c), WelcomeDecision.seen);
    });

    test('someone with a bean is an existing user, not a new one', () async {
      final c = _container(
        beans: FakeBeanRepository([const Bean(id: 'b', name: 'Guji')]),
      );

      expect(await decide(c), WelcomeDecision.existingUser);
    });
  });
}
