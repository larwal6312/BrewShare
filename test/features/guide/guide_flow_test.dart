import 'package:brewshare/app.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/guide/data/guide_progress.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';
import '../../helpers/fake_guide_store.dart';
import '../../helpers/fake_pantry_side_store.dart';
import '../../helpers/fake_tea_repository.dart';

final _brew = Brew(
  id: 'b1',
  brewedAt: DateTime(2026, 12, 1, 8),
  doseG: 18,
  details: const EspressoDetails(yieldG: 36),
);

Future<void> _pumpApp(
  WidgetTester tester,
  FakeGuideStore store, {
  List<Brew> brews = const [],
  List<Bean> beans = const [],
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  var next = 0;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        guideStoreProvider.overrideWithValue(store),
        brewRepositoryProvider.overrideWithValue(FakeBrewRepository(brews)),
        beanRepositoryProvider.overrideWithValue(FakeBeanRepository(beans)),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
        nowProvider.overrideWithValue(() => DateTime(2026, 12, 6, 9)),
        idGeneratorProvider.overrideWithValue(() => 'id-${++next}'),
      ],
      child: const BrewshareApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> _goTo(WidgetTester tester, String tab) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('the first open', () {
    testWidgets('shows the welcome pages instead of the app', (tester) async {
      await _pumpApp(tester, FakeGuideStore());

      expect(find.byKey(const Key('welcome-screen')), findsOneWidget);
      expect(find.text('Log every brew'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('Skip opens the app on the Diary and remembers it', (
      tester,
    ) async {
      final store = FakeGuideStore();
      await _pumpApp(tester, store);

      await _tap(tester, 'welcome-skip');

      expect(find.byKey(const Key('welcome-screen')), findsNothing);
      expect(find.text('No brews yet'), findsOneWidget);
      expect(store.saved, contains(GuideStep.welcome));
    });

    testWidgets('Not now on the last page opens the Diary', (tester) async {
      final store = FakeGuideStore();
      await _pumpApp(tester, store);
      await _tap(tester, 'welcome-next');
      await _tap(tester, 'welcome-next');

      await _tap(tester, 'welcome-done');

      expect(find.text('No brews yet'), findsOneWidget);
      expect(store.saved, contains(GuideStep.welcome));
    });

    testWidgets('Open the Pantry opens the app on the Pantry tab', (
      tester,
    ) async {
      final store = FakeGuideStore();
      await _pumpApp(tester, store);
      await _tap(tester, 'welcome-next');
      await _tap(tester, 'welcome-next');

      await _tap(tester, 'welcome-pantry');

      expect(find.text('No beans yet'), findsOneWidget);
      expect(find.text('No brews yet'), findsNothing);
      expect(store.saved, contains(GuideStep.welcome));
    });

    testWidgets('adds no beans, teas or brews of its own', (tester) async {
      await _pumpApp(tester, FakeGuideStore());
      await _tap(tester, 'welcome-skip');

      expect(find.text('No brews yet'), findsOneWidget);
      await _goTo(tester, 'Pantry');
      expect(find.text('No beans yet'), findsOneWidget);
    });

    testWidgets('does not come back on the next launch', (tester) async {
      await _pumpApp(tester, FakeGuideStore({GuideStep.welcome}));

      expect(find.byKey(const Key('welcome-screen')), findsNothing);
      expect(find.text('No brews yet'), findsOneWidget);
    });
  });

  group('someone who already uses the app', () {
    testWidgets('with brews never sees the welcome or the tips', (
      tester,
    ) async {
      final store = FakeGuideStore();
      await _pumpApp(tester, store, brews: [_brew]);

      expect(find.byKey(const Key('welcome-screen')), findsNothing);
      expect(find.byKey(const Key('diary-tip')), findsNothing);
      expect(store.saved, GuideStep.all);
    });

    testWidgets('with only a bean never sees it either', (tester) async {
      final store = FakeGuideStore();
      await _pumpApp(
        tester,
        store,
        beans: [const Bean(id: 'b', name: 'Guji')],
      );

      expect(find.byKey(const Key('welcome-screen')), findsNothing);
      expect(store.saved, GuideStep.all);
    });
  });

  group('the Help button', () {
    testWidgets('opens the welcome pages again, over the Diary', (
      tester,
    ) async {
      await _pumpApp(tester, FakeGuideStore({GuideStep.welcome}));

      await _tap(tester, 'help-button');

      expect(find.byKey(const Key('welcome-screen')), findsOneWidget);
    });

    testWidgets('Skip returns to the Diary', (tester) async {
      await _pumpApp(
        tester,
        FakeGuideStore({GuideStep.welcome}),
        brews: [_brew],
      );
      await _tap(tester, 'help-button');

      await _tap(tester, 'welcome-skip');

      expect(find.byKey(const Key('welcome-screen')), findsNothing);
      expect(find.byKey(const Key('help-button')), findsOneWidget);
    });

    testWidgets('Open the Pantry closes it and switches to the Pantry', (
      tester,
    ) async {
      await _pumpApp(tester, FakeGuideStore({GuideStep.welcome}));
      await _tap(tester, 'help-button');
      await _tap(tester, 'welcome-next');
      await _tap(tester, 'welcome-next');

      await _tap(tester, 'welcome-pantry');

      expect(find.byKey(const Key('welcome-screen')), findsNothing);
      expect(find.text('No beans yet'), findsOneWidget);
    });

    testWidgets('changes nothing that is saved', (tester) async {
      final store = FakeGuideStore({GuideStep.welcome});
      await _pumpApp(tester, store);

      await _tap(tester, 'help-button');
      await _tap(tester, 'welcome-skip');

      expect(store.saves, isEmpty);
    });

    testWidgets('is there for a new user with an empty Diary', (tester) async {
      await _pumpApp(tester, FakeGuideStore({GuideStep.welcome}));

      expect(find.byKey(const Key('help-button')), findsOneWidget);
      expect(find.byTooltip('How Brewshare works'), findsOneWidget);
    });
  });

  group('the tip on the Log tab', () {
    testWidgets('shows before the first brew', (tester) async {
      await _pumpApp(tester, FakeGuideStore({GuideStep.welcome}));

      await _goTo(tester, 'Log');

      expect(find.byKey(const Key('log-tip')), findsOneWidget);
    });

    testWidgets('Got it puts it away for good', (tester) async {
      final store = FakeGuideStore({GuideStep.welcome});
      await _pumpApp(tester, store);
      await _goTo(tester, 'Log');

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('log-tip')),
          matching: find.byKey(const Key('guide-tip-dismiss')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('log-tip')), findsNothing);
      expect(store.saved, contains(GuideStep.logTip));
    });

    testWidgets('does not show once there is a brew', (tester) async {
      await _pumpApp(
        tester,
        FakeGuideStore({GuideStep.welcome}),
        brews: [_brew],
      );

      await _goTo(tester, 'Log');

      expect(find.byKey(const Key('log-tip')), findsNothing);
    });

    testWidgets('does not show when it has been seen', (tester) async {
      await _pumpApp(
        tester,
        FakeGuideStore({GuideStep.welcome, GuideStep.logTip}),
      );

      await _goTo(tester, 'Log');

      expect(find.byKey(const Key('log-tip')), findsNothing);
    });

    testWidgets('the form is still there under the tip', (tester) async {
      await _pumpApp(tester, FakeGuideStore({GuideStep.welcome}));

      await _goTo(tester, 'Log');

      expect(find.byKey(const Key('method-field')), findsOneWidget);
      expect(find.byKey(const Key('save-button')), findsOneWidget);
    });
  });

  group('the tip on the Diary', () {
    testWidgets('shows once there is a brew, for a new user', (tester) async {
      await _pumpApp(
        tester,
        FakeGuideStore({GuideStep.welcome}),
        brews: [_brew],
      );

      expect(find.byKey(const Key('diary-tip')), findsOneWidget);
      expect(find.text('Espresso'), findsWidgets, reason: 'the brew is shown');
    });

    testWidgets('does not show on an empty Diary', (tester) async {
      await _pumpApp(tester, FakeGuideStore({GuideStep.welcome}));

      expect(find.byKey(const Key('diary-tip')), findsNothing);
    });

    testWidgets('Got it puts it away for good', (tester) async {
      final store = FakeGuideStore({GuideStep.welcome});
      await _pumpApp(tester, store, brews: [_brew]);

      await _tap(tester, 'guide-tip-dismiss');

      expect(find.byKey(const Key('diary-tip')), findsNothing);
      expect(store.saved, contains(GuideStep.diaryTip));
    });

    testWidgets('does not show when it has been seen', (tester) async {
      await _pumpApp(
        tester,
        FakeGuideStore({GuideStep.welcome, GuideStep.diaryTip}),
        brews: [_brew],
      );

      expect(find.byKey(const Key('diary-tip')), findsNothing);
    });
  });

  group('empty states point to the next step', () {
    testWidgets('the Diary says to use the Log tab', (tester) async {
      await _pumpApp(tester, FakeGuideStore({GuideStep.welcome}));

      expect(find.text('Tap Log to record your first brew.'), findsOneWidget);
    });

    testWidgets('the Pantry says to pick the bean when logging', (
      tester,
    ) async {
      await _pumpApp(tester, FakeGuideStore({GuideStep.welcome}));
      await _goTo(tester, 'Pantry');

      expect(
        find.text('Add the coffee you are using, then pick it when you log.'),
        findsOneWidget,
      );
    });
  });
}
