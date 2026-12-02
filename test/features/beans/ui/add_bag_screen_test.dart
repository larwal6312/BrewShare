import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/ui/add_bag_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_bean_repository.dart';

const _bean = Bean(id: 'a', name: 'Guji Natural');
final _first = Bag(
  id: 'g1',
  beanId: 'a',
  addedAt: DateTime(2026, 10, 1),
  roastDate: DateTime(2026, 10, 3),
  sizeG: 250,
);

class _FailingAddBagRepository extends FakeBeanRepository {
  _FailingAddBagRepository() : super([_bean], [_first]);

  @override
  Future<void> addBag(Bag bag) => Future.error(StateError('disk'));
}

Future<void> _open(WidgetTester tester, FakeBeanRepository repo) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        beanRepositoryProvider.overrideWithValue(repo),
        nowProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9, 30)),
        idGeneratorProvider.overrideWithValue(() => 'new-bag'),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AddBagScreen(beanId: 'a'),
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
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the bag form with a Save bag button', (tester) async {
    await _open(tester, FakeBeanRepository([_bean], [_first]));

    expect(find.text('Add bag'), findsOneWidget);
    expect(find.text('Save bag'), findsOneWidget);
    expect(find.byKey(const Key('roast-date-field')), findsOneWidget);
    expect(find.byKey(const Key('amount-field')), findsOneWidget);
  });

  testWidgets('saves a new bag for the bean, shows a message and closes', (
    tester,
  ) async {
    final repo = FakeBeanRepository([_bean], [_first]);
    await _open(tester, repo);

    await tester.enterText(find.byKey(const Key('amount-field')), '340');
    await tester.tap(find.byKey(const Key('roast-date-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.bags, hasLength(2));
    expect(
      repo.bags.last,
      Bag(
        id: 'new-bag',
        beanId: 'a',
        addedAt: DateTime(2026, 12, 1, 9, 30),
        roastDate: DateTime(2026, 12, 1),
        sizeG: 340,
      ),
    );
    expect(find.byType(AddBagScreen), findsNothing);
    expect(find.text('Bag added'), findsOneWidget);
  });

  testWidgets('leaves the existing bag alone', (tester) async {
    final repo = FakeBeanRepository([_bean], [_first]);
    await _open(tester, repo);

    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(repo.bags.first, _first);
    expect(repo.beans, [_bean]);
  });

  testWidgets('stays open when the form is not valid', (tester) async {
    final repo = FakeBeanRepository([_bean], [_first]);
    await _open(tester, repo);

    await tester.enterText(find.byKey(const Key('amount-field')), '99999');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.byType(AddBagScreen), findsOneWidget);
    expect(find.text('Use 1-5000 g'), findsOneWidget);
    expect(repo.bags, [_first]);
  });

  testWidgets('stays open with an error when saving fails', (tester) async {
    await _open(tester, _FailingAddBagRepository());

    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.byType(AddBagScreen), findsOneWidget);
    expect(find.text('Could not save the bag. Try again.'), findsOneWidget);
  });
}
