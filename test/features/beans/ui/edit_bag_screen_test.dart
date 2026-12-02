import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/ui/edit_bag_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_bean_repository.dart';

const _bean = Bean(id: 'a', name: 'Guji Natural');
final _bag = Bag(
  id: 'g1',
  beanId: 'a',
  addedAt: DateTime(2026, 11, 22),
  roastDate: DateTime(2026, 11, 20),
  sizeG: 250,
);
final _other = Bag(
  id: 'g2',
  beanId: 'a',
  addedAt: DateTime(2026, 10, 1),
  roastDate: DateTime(2026, 10, 3),
  sizeG: 340,
);

FakeBeanRepository _repo() => FakeBeanRepository([_bean], [_other, _bag]);

class _FailingUpdateRepository extends FakeBeanRepository {
  _FailingUpdateRepository() : super([_bean], [_bag]);

  @override
  Future<void> updateBag(Bag bag) => Future.error(StateError('disk'));
}

class _FailingDeleteRepository extends FakeBeanRepository {
  _FailingDeleteRepository() : super([_bean], [_bag]);

  @override
  Future<void> deleteBag(String id) => Future.error(StateError('disk'));
}

Future<void> _open(WidgetTester tester, FakeBeanRepository repo) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [beanRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EditBagScreen(bag: _bag),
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

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

Future<void> _delete(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('delete-button')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  group('editing', () {
    testWidgets('shows the bag filled in with a Save changes button', (
      tester,
    ) async {
      await _open(tester, _repo());

      expect(find.text('Edit bag'), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);
      expect(_text(tester, 'amount-field'), '250');
      expect(
        tester.widget<Text>(find.byKey(const Key('roast-date-text'))).data,
        'Nov 20, 2026',
      );
    });

    testWidgets(
      'saves the changes to that bag only, shows a message and closes',
      (tester) async {
        final repo = _repo();
        await _open(tester, repo);

        await tester.enterText(find.byKey(const Key('amount-field')), '500');
        await tester.tap(find.byKey(const Key('save-button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        final edited = repo.bags.firstWhere((b) => b.id == 'g1');
        expect(edited.sizeG, 500);
        expect(edited.roastDate, DateTime(2026, 11, 20));
        expect(edited.addedAt, DateTime(2026, 11, 22));
        expect(repo.bags.firstWhere((b) => b.id == 'g2'), _other);
        expect(find.byType(EditBagScreen), findsNothing);
        expect(find.text('Changes saved'), findsOneWidget);
      },
    );

    testWidgets('can clear the roast date and the size', (tester) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.enterText(find.byKey(const Key('amount-field')), '');
      await tester.tap(find.byKey(const Key('clear-date-button')));
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      final edited = repo.bags.firstWhere((b) => b.id == 'g1');
      expect(edited.sizeG, isNull);
      expect(edited.roastDate, isNull);
    });

    testWidgets('invalid input blocks saving and stays open', (tester) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.enterText(find.byKey(const Key('amount-field')), '99999');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditBagScreen), findsOneWidget);
      expect(repo.bags.firstWhere((b) => b.id == 'g1').sizeG, 250);
    });

    testWidgets('stays open with an error when saving fails', (tester) async {
      await _open(tester, _FailingUpdateRepository());

      await tester.enterText(find.byKey(const Key('amount-field')), '300');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditBagScreen), findsOneWidget);
      expect(find.text('Could not save the bag. Try again.'), findsOneWidget);
      expect(_text(tester, 'amount-field'), '300');
    });
  });

  group('deleting', () {
    testWidgets('removes only that bag, closes, and offers Undo', (
      tester,
    ) async {
      final repo = _repo();
      await _open(tester, repo);

      await _delete(tester);

      expect(find.byType(EditBagScreen), findsNothing);
      expect(repo.bags, [_other]);
      expect(repo.beans, [_bean], reason: 'the bean stays');
      expect(find.text('Bag deleted'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
    });

    testWidgets('Undo brings the bag back unchanged', (tester) async {
      final repo = _repo();
      await _open(tester, repo);
      await _delete(tester);

      await tester.tap(find.text('Undo'));
      await tester.pump();

      expect(repo.bags, unorderedEquals([_other, _bag]));
    });

    testWidgets('tells you if deleting fails and keeps the bag', (
      tester,
    ) async {
      final repo = _FailingDeleteRepository();
      await _open(tester, repo);

      await _delete(tester);

      expect(find.text('Could not delete the bag.'), findsOneWidget);
      expect(find.text('Bag deleted'), findsNothing);
      expect(repo.bags, [_bag]);
    });
  });
}
