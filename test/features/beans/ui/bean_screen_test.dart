import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/domain/bean_repository.dart';
import 'package:brewshare/features/beans/ui/add_bag_screen.dart';
import 'package:brewshare/features/beans/ui/bag_tile.dart';
import 'package:brewshare/features/beans/ui/bean_screen.dart';
import 'package:brewshare/features/beans/ui/edit_bag_screen.dart';
import 'package:brewshare/features/beans/ui/edit_bean_screen.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/shares.dart';
import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';

final _now = DateTime(2026, 12, 1, 15);

const _guji = Bean(
  id: 'a',
  name: 'Guji Natural',
  roaster: 'Onyx',
  origin: 'Ethiopia',
  roastLevel: RoastLevel.light,
);
const _kenya = Bean(id: 'b', name: 'Kenya AA');

Bag _bag(String id, String bean, DateTime roast, {double? size = 250}) => Bag(
  id: id,
  beanId: bean,
  addedAt: DateTime(2026, 11, 1),
  roastDate: roast,
  sizeG: size,
);

final _old = _bag('old', 'a', DateTime(2026, 10, 3));
final _recent = _bag('new', 'a', DateTime(2026, 11, 21), size: 340);

Brew _shot(String id, String bag, {double dose = 18}) => Brew(
  id: id,
  brewedAt: DateTime(2026, 12, 1, 8),
  doseG: dose,
  details: EspressoDetails(yieldG: 36),
  beanId: 'a',
  bagShares: wholeFrom(bag, dose),
);

/// Opens the bean page on top of a page, so it has somewhere to close to.
Future<void> _open(
  WidgetTester tester,
  BeanRepository beans, {
  FakeBrewRepository? brews,
  String beanId = 'a',
  bool openIt = true,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  var next = 0;
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        beanRepositoryProvider.overrideWithValue(beans),
        brewRepositoryProvider.overrideWithValue(brews ?? FakeBrewRepository()),
        nowProvider.overrideWithValue(() => _now),
        idGeneratorProvider.overrideWithValue(() => 'new-${++next}'),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BeanScreen(beanId: beanId),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (openIt) {
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }
}

/// A change in the data takes a frame, and what is worked out from it another.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

List<String> _tileTitles(WidgetTester tester) => [
  for (final tile in tester.widgetList<BagTile>(find.byType(BagTile)))
    tile.bag.id,
];

void main() {
  group('the bean', () {
    testWidgets('shows its name, and roaster, origin and roast level', (
      tester,
    ) async {
      await _open(tester, FakeBeanRepository([_guji], [_old]));

      expect(find.text('Guji Natural'), findsOneWidget);
      expect(find.text('Onyx · Ethiopia · Light'), findsOneWidget);
    });

    testWidgets('a bean with only a name shows no details line', (
      tester,
    ) async {
      await _open(
        tester,
        FakeBeanRepository([const Bean(id: 'a', name: 'Plain')], [_old]),
      );

      expect(find.text('Plain'), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
    });

    testWidgets('says so when the bean does not exist', (tester) async {
      await _open(tester, FakeBeanRepository([_kenya]));

      expect(find.text('This bean no longer exists'), findsOneWidget);
      expect(find.byKey(const Key('add-bag-button')), findsNothing);
    });

    testWidgets('shows a spinner while loading', (tester) async {
      await _open(tester, NeverLoadingBeanRepository(), openIt: false);

      await tester.tap(find.text('open'));
      await tester.pump(); // a spinner never settles, so don't wait for it
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows a message when loading fails', (tester) async {
      await _open(tester, FailingBeanRepository());

      expect(find.text('Could not load this bean'), findsOneWidget);
    });

    testWidgets('says so if the bean is deleted while open', (tester) async {
      final repo = FakeBeanRepository([_guji], [_old]);
      await _open(tester, repo);

      await repo.delete('a');
      await _settle(tester);

      expect(find.text('This bean no longer exists'), findsOneWidget);
    });
  });

  group('its bags', () {
    testWidgets('are listed oldest first, however they were added', (
      tester,
    ) async {
      await _open(tester, FakeBeanRepository([_guji], [_recent, _old]));

      expect(_tileTitles(tester), ['old', 'new']);
      final first = tester.getTopLeft(find.text('Roasted Oct 3, 2026')).dy;
      final second = tester.getTopLeft(find.text('Roasted Nov 21, 2026')).dy;
      expect(first, lessThan(second));
    });

    testWidgets("only show this bean's bags", (tester) async {
      await _open(
        tester,
        FakeBeanRepository(
          [_guji, _kenya],
          [_old, _bag('kenya', 'b', DateTime(2026, 11, 1))],
        ),
      );

      expect(_tileTitles(tester), ['old']);
    });

    testWidgets('show their own roast age and amount left', (tester) async {
      await _open(tester, FakeBeanRepository([_guji], [_old, _recent]));

      expect(find.text('59 days off roast'), findsOneWidget);
      expect(find.text('10 days off roast'), findsOneWidget);
      expect(find.text('250 g left'), findsOneWidget);
      expect(find.text('340 g left'), findsOneWidget);
    });

    testWidgets('take the shots counted against each off its own bag', (
      tester,
    ) async {
      await _open(
        tester,
        FakeBeanRepository([_guji], [_old, _recent]),
        brews: FakeBrewRepository([
          _shot('1', 'old'),
          _shot('2', 'old', dose: 17.5),
          _shot('3', 'new', dose: 20),
        ]),
      );

      expect(find.text('214.5 g left'), findsOneWidget);
      expect(find.text('320 g left'), findsOneWidget);
    });

    testWidgets('say when there are none, and offer to add one', (
      tester,
    ) async {
      await _open(tester, FakeBeanRepository([_guji]));

      expect(find.byKey(const Key('no-bags-note')), findsOneWidget);
      expect(find.byType(BagTile), findsNothing);
      expect(find.byKey(const Key('add-bag-button')), findsOneWidget);
    });
  });

  group('which bag is in use', () {
    testWidgets('is the oldest, to begin with', (tester) async {
      await _open(tester, FakeBeanRepository([_guji], [_recent, _old]));

      expect(find.byKey(const Key('in-use-label')), findsOneWidget);
      final label = tester.getTopLeft(find.byKey(const Key('in-use-label'))).dy;
      final oldTile = tester.getTopLeft(find.text('Roasted Oct 3, 2026')).dy;
      final newTile = tester.getTopLeft(find.text('Roasted Nov 21, 2026')).dy;
      expect((label - oldTile).abs(), lessThan((label - newTile).abs()));
    });

    testWidgets('moves to the next bag once the oldest is used up', (
      tester,
    ) async {
      await _open(
        tester,
        FakeBeanRepository([_guji], [_old, _recent]),
        brews: FakeBrewRepository([_shot('1', 'old', dose: 250)]),
      );

      final tiles = tester.widgetList<BagTile>(find.byType(BagTile)).toList();
      expect(tiles.firstWhere((t) => t.bag.id == 'old').isCurrent, isFalse);
      expect(tiles.firstWhere((t) => t.bag.id == 'new').isCurrent, isTrue);
    });

    testWidgets('is nothing when every bag is used up', (tester) async {
      await _open(
        tester,
        FakeBeanRepository([_guji], [_old, _recent]),
        brews: FakeBrewRepository([
          _shot('1', 'old', dose: 250),
          _shot('2', 'new', dose: 340),
        ]),
      );

      expect(find.byKey(const Key('in-use-label')), findsNothing);
      expect(find.byKey(const Key('used-up-note')), findsNWidgets(2));
    });

    testWidgets('follows shots being deleted', (tester) async {
      final brews = FakeBrewRepository([_shot('1', 'old', dose: 250)]);
      await _open(
        tester,
        FakeBeanRepository([_guji], [_old, _recent]),
        brews: brews,
      );
      expect(
        tester
            .widgetList<BagTile>(find.byType(BagTile))
            .firstWhere((t) => t.bag.id == 'new')
            .isCurrent,
        isTrue,
      );

      await brews.delete('1');
      await _settle(tester);

      expect(
        tester
            .widgetList<BagTile>(find.byType(BagTile))
            .firstWhere((t) => t.bag.id == 'old')
            .isCurrent,
        isTrue,
      );
    });
  });

  group('adding a bag', () {
    testWidgets('the Add bag button opens the add screen', (tester) async {
      await _open(tester, FakeBeanRepository([_guji], [_old]));

      await tester.tap(find.byKey(const Key('add-bag-button')));
      await tester.pumpAndSettle();

      expect(find.byType(AddBagScreen), findsOneWidget);
    });

    testWidgets(
      'a bag added there shows in the list, and the oldest stays in use',
      (tester) async {
        final repo = FakeBeanRepository([_guji], [_old]);
        await _open(tester, repo);

        await tester.tap(find.byKey(const Key('add-bag-button')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('amount-field')), '340');
        await tester.tap(find.byKey(const Key('roast-date-field')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('save-button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await _settle(tester);

        expect(find.byType(BagTile), findsNWidgets(2));
        expect(find.text('Roasted Dec 1, 2026'), findsOneWidget);
        expect(find.text('340 g left'), findsOneWidget);
        final tiles = tester.widgetList<BagTile>(find.byType(BagTile)).toList();
        expect(tiles.firstWhere((t) => t.bag.id == 'old').isCurrent, isTrue);
      },
    );

    testWidgets('the first bag of a bean with none can be added', (
      tester,
    ) async {
      await _open(tester, FakeBeanRepository([_guji]));

      await tester.tap(find.byKey(const Key('add-bag-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await _settle(tester);

      expect(find.byType(BagTile), findsOneWidget);
      expect(find.byKey(const Key('no-bags-note')), findsNothing);
    });
  });

  group('editing and deleting a bag', () {
    testWidgets('tapping a bag opens its edit screen', (tester) async {
      await _open(tester, FakeBeanRepository([_guji], [_old, _recent]));

      await tester.tap(find.text('Roasted Nov 21, 2026'));
      await tester.pumpAndSettle();

      expect(find.byType(EditBagScreen), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('amount-field')))
            .controller!
            .text,
        '340',
      );
    });

    testWidgets('a saved edit shows in the list straight away', (tester) async {
      await _open(tester, FakeBeanRepository([_guji], [_old]));
      await tester.tap(find.byType(BagTile));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('amount-field')), '500');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await _settle(tester);

      expect(find.text('500 g left'), findsOneWidget);
      expect(find.text('250 g left'), findsNothing);
    });

    testWidgets('deleting a bag removes it, and Undo puts it back', (
      tester,
    ) async {
      await _open(tester, FakeBeanRepository([_guji], [_old, _recent]));
      await tester.tap(find.text('Roasted Oct 3, 2026'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await _settle(tester);

      expect(_tileTitles(tester), ['new']);
      expect(find.text('Bag deleted'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pump();
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 500));

      expect(_tileTitles(tester), ['old', 'new']);
    });

    testWidgets('deleting the bag in use moves "In use" to the next one', (
      tester,
    ) async {
      await _open(tester, FakeBeanRepository([_guji], [_old, _recent]));
      await tester.tap(find.text('Roasted Oct 3, 2026'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await _settle(tester);

      final tile = tester.widget<BagTile>(find.byType(BagTile));
      expect(tile.bag.id, 'new');
      expect(tile.isCurrent, isTrue);
    });
  });

  group('editing and deleting the bean', () {
    testWidgets('the edit button opens the bean edit screen, filled in', (
      tester,
    ) async {
      await _open(tester, FakeBeanRepository([_guji], [_old]));

      await tester.tap(find.byKey(const Key('edit-bean-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditBeanScreen), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('name-field')))
            .controller!
            .text,
        'Guji Natural',
      );
    });

    testWidgets('a rename shows in the title straight away', (tester) async {
      await _open(tester, FakeBeanRepository([_guji], [_old]));
      await tester.tap(find.byKey(const Key('edit-bean-button')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('name-field')),
        'Guji Washed',
      );
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(EditBeanScreen), findsNothing);
      expect(find.text('Guji Washed'), findsOneWidget);
      expect(find.text('Guji Natural'), findsNothing);
    });

    testWidgets('deleting the bean closes both screens and leaves Undo', (
      tester,
    ) async {
      final repo = FakeBeanRepository([_guji], [_old, _recent]);
      await _open(tester, repo);
      await tester.tap(find.byKey(const Key('edit-bean-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(EditBeanScreen), findsNothing);
      expect(find.byType(BeanScreen), findsNothing);
      expect(
        find.text('open'),
        findsOneWidget,
        reason: 'back on the page underneath',
      );
      expect(repo.beans, isEmpty);
      expect(repo.bags, isEmpty);
      expect(find.text('Bean deleted'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pump();

      expect(repo.beans, [_guji]);
      expect(repo.bags, unorderedEquals([_old, _recent]));
    });
  });

  group('bags that are used up', () {
    testWidgets('are struck through, with a note saying when they go', (
      tester,
    ) async {
      await _open(
        tester,
        FakeBeanRepository([_guji], [_old, _recent]),
        brews: FakeBrewRepository([_shot('1', 'old', dose: 250)]),
      );

      final note = find.byKey(const Key('used-up-note'));
      expect(note, findsOneWidget);
      expect(
        tester.widget<Text>(note).data,
        'Used up. Removed on Dec 31, 2026',
        reason: 'the last shot was on Dec 1',
      );
      expect(
        tester.widget<Text>(find.text('Roasted Oct 3, 2026')).style?.decoration,
        TextDecoration.lineThrough,
      );
    });

    testWidgets('stay at the top, above the bag in use', (tester) async {
      await _open(
        tester,
        FakeBeanRepository([_guji], [_old, _recent]),
        brews: FakeBrewRepository([_shot('1', 'old', dose: 250)]),
      );

      expect(_tileTitles(tester), ['old', 'new']);
      final tiles = tester.widgetList<BagTile>(find.byType(BagTile)).toList();
      expect(tiles.last.isCurrent, isTrue);
      expect(tiles.first.isCurrent, isFalse);
    });

    testWidgets(
      'give their beans back when the shot that used them up is deleted',
      (tester) async {
        final brews = FakeBrewRepository([_shot('1', 'old', dose: 250)]);
        await _open(
          tester,
          FakeBeanRepository([_guji], [_old, _recent]),
          brews: brews,
        );
        expect(find.byKey(const Key('used-up-note')), findsOneWidget);

        await brews.delete('1');
        await _settle(tester);

        expect(find.byKey(const Key('used-up-note')), findsNothing);
        expect(find.text('250 g left'), findsOneWidget);
      },
    );

    testWidgets('a bag with no size is never struck through', (tester) async {
      await _open(
        tester,
        FakeBeanRepository(
          [_guji],
          [_bag('x', 'a', DateTime(2026, 10, 3), size: null)],
        ),
        brews: FakeBrewRepository([_shot('1', 'x', dose: 5000)]),
      );

      expect(find.byKey(const Key('used-up-note')), findsNothing);
    });

    testWidgets('a bag split across by one shot shows how much each gave', (
      tester,
    ) async {
      await _open(
        tester,
        FakeBeanRepository(
          [_guji],
          [_bag('small', 'a', DateTime(2026, 10, 3), size: 10), _recent],
        ),
        brews: FakeBrewRepository([
          Brew(
            id: '1',
            brewedAt: DateTime(2026, 12, 1, 8),
            doseG: 18,
            details: EspressoDetails(yieldG: 36),
            beanId: 'a',
            bagShares: const [
              BagShare(bagId: 'small', grams: 10),
              BagShare(bagId: 'new', grams: 8),
            ],
          ),
        ]),
      );

      expect(find.byKey(const Key('used-up-note')), findsOneWidget);
      expect(
        find.text('332 g left'),
        findsOneWidget,
        reason: '340 minus the 8 g that spilled over',
      );
    });
  });
}
