import '../../../helpers/shares.dart';
import '../../../helpers/fake_brew_repository.dart';

import 'package:brewshare/features/brews/domain/brew_repository.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/domain/bean_repository.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/beans/ui/add_bean_screen.dart';
import 'package:brewshare/features/beans/ui/bag_tile.dart';
import 'package:brewshare/features/beans/ui/bean_card.dart';
import 'package:brewshare/features/beans/ui/bean_screen.dart';
import 'package:brewshare/features/beans/ui/beans_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_bean_repository.dart';

final _now = DateTime(2026, 12, 1, 15);

Bag _bagOf(
  String bean, {
  String? id,
  DateTime? roast,
  double? size,
  DateTime? added,
}) => Bag(
  id: id ?? 'bag-$bean',
  beanId: bean,
  addedAt: added ?? DateTime(2026, 11, 1),
  roastDate: roast,
  sizeG: size,
);

Future<void> _pump(
  WidgetTester tester,
  BeanRepository repo, {
  BrewRepository? brews,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        beanRepositoryProvider.overrideWithValue(repo),
        brewRepositoryProvider.overrideWithValue(brews ?? FakeBrewRepository()),
        nowProvider.overrideWithValue(() => _now),
      ],
      child: const MaterialApp(home: BeansScreen()),
    ),
  );
  await tester.pump();
}

/// Lets a change in the shots reach the screen: the shots, then the amounts
/// worked out from them, each take a frame.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('shows the title, the empty state and the Add bean button', (
    tester,
  ) async {
    await _pump(tester, FakeBeanRepository());

    expect(find.text('Your beans'), findsOneWidget);
    expect(find.text('No beans yet'), findsOneWidget);
    expect(
      find.text('Add the coffee you are using, then pick it when you log.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('add-bean-button')), findsOneWidget);
    expect(find.byType(BeanCard), findsNothing);
  });

  testWidgets('shows a spinner while loading', (tester) async {
    await _pump(tester, NeverLoadingBeanRepository());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No beans yet'), findsNothing);
  });

  testWidgets('shows a message when loading fails', (tester) async {
    await _pump(tester, FailingBeanRepository());

    expect(find.text('Could not load your beans'), findsOneWidget);
    expect(find.byType(BeanCard), findsNothing);
  });

  testWidgets('lists every bean as a card, in the order given', (tester) async {
    await _pump(
      tester,
      FakeBeanRepository([
        const Bean(id: 'a', name: 'First'),
        const Bean(id: 'b', name: 'Second'),
        const Bean(id: 'c', name: 'Third'),
      ]),
    );

    expect(find.byType(BeanCard), findsNWidgets(3));
    expect(find.text('No beans yet'), findsNothing);
    // The fake lists the most recently added first, like the real database.
    final first = tester.getTopLeft(find.text('Third')).dy;
    final last = tester.getTopLeft(find.text('First')).dy;
    expect(first, lessThan(last));
  });

  testWidgets('works out days off roast from the current date', (tester) async {
    await _pump(
      tester,
      FakeBeanRepository(
        [const Bean(id: 'a', name: 'Guji')],
        [_bagOf('a', roast: DateTime(2026, 11, 21))],
      ),
    );

    expect(find.text('10 days off roast'), findsOneWidget);
  });

  testWidgets('the Add bean button opens the add screen', (tester) async {
    await _pump(tester, FakeBeanRepository());

    await tester.tap(find.byKey(const Key('add-bean-button')));
    await tester.pumpAndSettle();

    expect(find.byType(AddBeanScreen), findsOneWidget);
  });

  testWidgets('a bean added elsewhere appears without reopening', (
    tester,
  ) async {
    final repo = FakeBeanRepository();
    await _pump(tester, repo);
    expect(find.byType(BeanCard), findsNothing);

    await repo.add(const Bean(id: 'new', name: 'Fresh Bag'), _bagOf('new'));
    await tester.pump();

    expect(find.text('Fresh Bag'), findsOneWidget);
    expect(find.text('No beans yet'), findsNothing);
  });

  testWidgets('the last card can be scrolled clear of the button', (
    tester,
  ) async {
    final beans = [
      for (var i = 0; i < 30; i++) Bean(id: '$i', name: 'Bean $i'),
    ];
    await _pump(tester, FakeBeanRepository(beans));

    await tester.scrollUntilVisible(
      find.text('Bean 0'),
      500,
      scrollable: find.byType(Scrollable).first,
    );

    final card = tester.getRect(find.widgetWithText(BeanCard, 'Bean 0'));
    final button = tester.getRect(find.byKey(const Key('add-bean-button')));
    expect(card.bottom, lessThanOrEqualTo(button.top));
  });

  group('opening a bean from the list', () {
    const guji = Bean(id: 'a', name: 'Guji Natural', roaster: 'Onyx');
    final gujiBag = _bagOf('a', size: 250);

    testWidgets("tapping a card opens that bean's page with its bags", (
      tester,
    ) async {
      await _pump(tester, FakeBeanRepository([guji], [gujiBag]));

      await tester.tap(find.byType(BeanCard));
      await tester.pumpAndSettle();

      expect(find.byType(BeanScreen), findsOneWidget);
      expect(find.byType(BagTile), findsOneWidget);
    });

    testWidgets('only the tapped bean is opened', (tester) async {
      await _pump(
        tester,
        FakeBeanRepository(
          [guji, const Bean(id: 'b', name: 'Other Bag')],
          [gujiBag, _bagOf('b')],
        ),
      );

      await tester.tap(find.text('Other Bag'));
      await tester.pumpAndSettle();

      expect(tester.widget<BeanScreen>(find.byType(BeanScreen)).beanId, 'b');
    });

    testWidgets('a rename made on the bean page shows in the list', (
      tester,
    ) async {
      await _pump(tester, FakeBeanRepository([guji], [gujiBag]));
      await tester.tap(find.byType(BeanCard));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-bean-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('name-field')),
        'Guji Washed',
      );
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Guji Washed'), findsOneWidget);
      expect(find.text('Guji Natural'), findsNothing);
    });

    testWidgets(
      'a bag added on the bean page changes nothing while the oldest has some left',
      (tester) async {
        final beans = FakeBeanRepository([guji], [gujiBag]);
        await _pump(tester, beans);
        await tester.tap(find.byType(BeanCard));
        await tester.pumpAndSettle();

        await beans.addBag(_bagOf('a', id: 'extra', size: 340));
        await _settle(tester);
        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.text('250 g left'), findsOneWidget);
        expect(find.text('340 g left'), findsNothing);
      },
    );

    testWidgets(
      'deleting from the bean page empties the list, and Undo brings it back',
      (tester) async {
        await _pump(tester, FakeBeanRepository([guji], [gujiBag]));
        await tester.tap(find.byType(BeanCard));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('edit-bean-button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('delete-button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(BeanScreen), findsNothing);
        expect(find.byType(BeanCard), findsNothing);
        expect(find.text('No beans yet'), findsOneWidget);
        expect(find.text('Bean deleted'), findsOneWidget);

        await tester.tap(find.text('Undo'));
        await tester.pump();
        await _settle(tester);
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(BeanCard), findsOneWidget);
        expect(find.text('Guji Natural'), findsOneWidget);
        expect(
          find.text('250 g left'),
          findsOneWidget,
          reason: 'its bag came back too',
        );
      },
    );
  });

  group('the bag on each card', () {
    const guji = Bean(id: 'a', name: 'Guji');
    const kenya = Bean(id: 'b', name: 'Kenya');

    Brew shot(String id, {String? bean = 'a', String? bag, double dose = 18}) =>
        Brew(
          id: id,
          brewedAt: DateTime(2026, 12, 1, 8),
          doseG: dose,
          details: EspressoDetails(yieldG: 36),
          beanId: bean,
          bagShares: wholeFrom(bag ?? 'bag-$bean', dose),
        );

    testWidgets('a bag with no shots against it is full', (tester) async {
      await _pump(tester, FakeBeanRepository([guji], [_bagOf('a', size: 250)]));

      expect(find.text('250 g left'), findsOneWidget);
    });

    testWidgets('each shot takes its dose off the bag', (tester) async {
      await _pump(
        tester,
        FakeBeanRepository([guji], [_bagOf('a', size: 250)]),
        brews: FakeBrewRepository([shot('1'), shot('2', dose: 17.5)]),
      );

      expect(find.text('214.5 g left'), findsOneWidget);
    });

    testWidgets('shots on other bags or no bag do not count', (tester) async {
      await _pump(
        tester,
        FakeBeanRepository([guji], [_bagOf('a', size: 250)]),
        brews: FakeBrewRepository([
          shot('1', bean: 'other'),
          Brew(
            id: '2',
            brewedAt: DateTime(2026, 12, 1, 8),
            doseG: 18,
            details: EspressoDetails(yieldG: 36),
          ),
        ]),
      );

      expect(find.text('250 g left'), findsOneWidget);
    });

    testWidgets('each bean shows its own bag', (tester) async {
      await _pump(
        tester,
        FakeBeanRepository(
          [guji, kenya],
          [_bagOf('a', size: 250), _bagOf('b', size: 340)],
        ),
        brews: FakeBrewRepository([
          shot('1', bean: 'a'),
          shot('2', bean: 'b', dose: 20),
        ]),
      );

      expect(find.text('232 g left'), findsOneWidget);
      expect(find.text('320 g left'), findsOneWidget);
    });

    testWidgets('using up the only bag says all bags are used up', (
      tester,
    ) async {
      await _pump(
        tester,
        FakeBeanRepository([guji], [_bagOf('a', size: 30)]),
        brews: FakeBrewRepository([shot('1'), shot('2')]),
      );

      expect(find.text('All bags used up'), findsOneWidget);
      expect(find.textContaining('g left'), findsNothing);
    });

    testWidgets('a bag with no size shows no amount, whatever is used', (
      tester,
    ) async {
      await _pump(
        tester,
        FakeBeanRepository([guji], [_bagOf('a')]),
        brews: FakeBrewRepository([shot('1')]),
      );

      expect(find.textContaining('left'), findsNothing);
    });

    testWidgets('a bean with no bag shows no amount', (tester) async {
      await _pump(tester, FakeBeanRepository([guji]));

      expect(find.textContaining('left'), findsNothing);
      expect(find.byType(BeanCard), findsOneWidget);
    });

    testWidgets('changes as shots are edited, deleted and brought back', (
      tester,
    ) async {
      final brews = FakeBrewRepository([shot('1')]);
      await _pump(
        tester,
        FakeBeanRepository([guji], [_bagOf('a', size: 250)]),
        brews: brews,
      );
      expect(find.text('232 g left'), findsOneWidget);

      await brews.update(shot('1', dose: 20));
      await _settle(tester);
      expect(find.text('230 g left'), findsOneWidget);

      await brews.delete('1');
      await _settle(tester);
      expect(find.text('250 g left'), findsOneWidget);

      await brews.restore('1');
      await _settle(tester);
      expect(find.text('230 g left'), findsOneWidget);
    });

    testWidgets('moving a shot to another bean moves the grams', (
      tester,
    ) async {
      final brews = FakeBrewRepository([shot('1')]);
      await _pump(
        tester,
        FakeBeanRepository(
          [guji, kenya],
          [_bagOf('a', size: 250), _bagOf('b', size: 340)],
        ),
        brews: brews,
      );
      expect(find.text('232 g left'), findsOneWidget);
      expect(find.text('340 g left'), findsOneWidget);

      await brews.update(shot('1', bean: 'b'));
      await _settle(tester);

      expect(find.text('250 g left'), findsOneWidget);
      expect(find.text('322 g left'), findsOneWidget);
    });
  });

  group('a bean with several bags', () {
    const guji = Bean(id: 'a', name: 'Guji');

    final oldBag = _bagOf(
      'a',
      id: 'old',
      roast: DateTime(2026, 10, 3),
      size: 250,
    );
    final newBag = _bagOf(
      'a',
      id: 'new',
      roast: DateTime(2026, 11, 21),
      size: 340,
    );

    Brew shot(String id, String bag, {double dose = 18}) => Brew(
      id: id,
      brewedAt: DateTime(2026, 12, 1, 8),
      doseG: dose,
      details: EspressoDetails(yieldG: 36),
      beanId: 'a',
      bagShares: wholeFrom(bag, dose),
    );

    testWidgets('the card shows the oldest bag first', (tester) async {
      await _pump(tester, FakeBeanRepository([guji], [newBag, oldBag]));

      expect(find.byType(BeanCard), findsOneWidget);
      expect(find.text('59 days off roast'), findsOneWidget);
      expect(find.text('250 g left'), findsOneWidget);
      expect(find.text('340 g left'), findsNothing);
    });

    testWidgets('moves on to the next bag once the oldest is used up', (
      tester,
    ) async {
      await _pump(
        tester,
        FakeBeanRepository([guji], [oldBag, newBag]),
        brews: FakeBrewRepository([shot('1', 'old', dose: 250)]),
      );

      expect(find.text('10 days off roast'), findsOneWidget);
      expect(find.text('340 g left'), findsOneWidget);
    });

    testWidgets('says all bags are used up when every bag is', (tester) async {
      await _pump(
        tester,
        FakeBeanRepository([guji], [oldBag, newBag]),
        brews: FakeBrewRepository([
          shot('1', 'old', dose: 250),
          shot('2', 'new', dose: 340),
        ]),
      );

      expect(find.text('All bags used up'), findsOneWidget);
      expect(find.textContaining('off roast'), findsNothing);
    });

    testWidgets('a bean with no bags does not say all bags are used up', (
      tester,
    ) async {
      await _pump(tester, FakeBeanRepository([guji]));

      expect(find.text('All bags used up'), findsNothing);
    });

    testWidgets('goes back to the older bag when shots are deleted', (
      tester,
    ) async {
      final brews = FakeBrewRepository([shot('1', 'old', dose: 250)]);
      await _pump(
        tester,
        FakeBeanRepository([guji], [oldBag, newBag]),
        brews: brews,
      );
      expect(find.text('340 g left'), findsOneWidget);

      await brews.delete('1');
      await _settle(tester);

      expect(find.text('250 g left'), findsOneWidget);
    });

    testWidgets(
      'a new bag added later is shown only after the older ones run out',
      (tester) async {
        final beans = FakeBeanRepository([guji], [oldBag]);
        await _pump(tester, beans);
        expect(find.text('250 g left'), findsOneWidget);

        await beans.addBag(newBag);
        await _settle(tester);

        expect(
          find.text('250 g left'),
          findsOneWidget,
          reason: 'still on the older bag',
        );
      },
    );
  });
}
