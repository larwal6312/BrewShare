import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/ui/edit_bean_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_bean_repository.dart';

const _stored = Bean(
  id: 'a',
  name: 'Guji Natural',
  roaster: 'Onyx',
  origin: 'Ethiopia',
  roastLevel: RoastLevel.light,
);

final _bagOne = Bag(
  id: 'g1',
  beanId: 'a',
  addedAt: DateTime(2026, 10, 1),
  roastDate: DateTime(2026, 10, 3),
  sizeG: 250,
);
final _bagTwo = Bag(
  id: 'g2',
  beanId: 'a',
  addedAt: DateTime(2026, 11, 22),
  roastDate: DateTime(2026, 11, 20),
  sizeG: 340,
);

FakeBeanRepository _repo() => FakeBeanRepository([_stored], [_bagOne, _bagTwo]);

class _FailingUpdateRepository extends FakeBeanRepository {
  _FailingUpdateRepository() : super([_stored], [_bagOne]);

  @override
  Future<void> update(Bean bean) => Future.error(StateError('disk'));
}

class _FailingDeleteRepository extends FakeBeanRepository {
  _FailingDeleteRepository() : super([_stored], [_bagOne]);

  @override
  Future<void> delete(String id) => Future.error(StateError('disk'));
}

/// What the screen handed back when it closed, if it did.
bool? _result;

/// Opens the screen on top of a page, so closing it has somewhere to go.
Future<void> _open(WidgetTester tester, FakeBeanRepository repo) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  _result = null;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [beanRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  _result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => const EditBeanScreen(bean: _stored),
                    ),
                  );
                },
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

/// Taps delete and lets the screen close and the message slide in.
Future<void> _delete(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('delete-button')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  group('editing', () {
    testWidgets('shows the coffee fields filled in, and no bag fields', (
      tester,
    ) async {
      await _open(tester, _repo());

      expect(find.text('Edit bean'), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);
      expect(_text(tester, 'name-field'), 'Guji Natural');
      expect(_text(tester, 'roaster-field'), 'Onyx');
      expect(find.byKey(const Key('amount-field')), findsNothing);
      expect(find.byKey(const Key('roast-date-field')), findsNothing);
    });

    testWidgets('saves the changes, keeps the id, shows a message and closes', (
      tester,
    ) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.enterText(
        find.byKey(const Key('name-field')),
        'Guji Washed',
      );
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(repo.beans.single.id, 'a');
      expect(repo.beans.single.name, 'Guji Washed');
      expect(find.byType(EditBeanScreen), findsNothing);
      expect(find.text('Changes saved'), findsOneWidget);
      expect(_result, isNull, reason: 'saving is not a delete');
    });

    testWidgets('leaves its bags alone', (tester) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.enterText(find.byKey(const Key('name-field')), 'Renamed');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(repo.bags, [_bagOne, _bagTwo]);
    });

    testWidgets('can clear optional values', (tester) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.enterText(find.byKey(const Key('roaster-field')), '');
      await tester.tap(find.text('Light'));
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(repo.beans.single.roaster, isNull);
      expect(repo.beans.single.roastLevel, isNull);
    });

    testWidgets('invalid input blocks saving and stays open', (tester) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.enterText(find.byKey(const Key('name-field')), '');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(find.text('Required'), findsOneWidget);
      expect(find.byType(EditBeanScreen), findsOneWidget);
      expect(repo.beans.single.name, 'Guji Natural');
    });

    testWidgets('stays open with an error when saving fails', (tester) async {
      await _open(tester, _FailingUpdateRepository());

      await tester.enterText(find.byKey(const Key('name-field')), 'New name');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditBeanScreen), findsOneWidget);
      expect(find.text('Could not save the bean. Try again.'), findsOneWidget);
      expect(_text(tester, 'name-field'), 'New name');
    });
  });

  group('deleting', () {
    testWidgets('removes the bean and all its bags, closes, and offers Undo', (
      tester,
    ) async {
      final repo = _repo();
      await _open(tester, repo);

      await _delete(tester);

      expect(find.byType(EditBeanScreen), findsNothing);
      expect(repo.beans, isEmpty);
      expect(repo.bags, isEmpty);
      expect(find.text('Bean deleted'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
    });

    testWidgets('tells the page underneath that the bean is gone', (
      tester,
    ) async {
      await _open(tester, _repo());

      await _delete(tester);

      expect(_result, isTrue);
    });

    testWidgets('Undo brings the bean and all its bags back unchanged', (
      tester,
    ) async {
      final repo = _repo();
      await _open(tester, repo);
      await _delete(tester);

      await tester.tap(find.text('Undo'));
      await tester.pump();

      expect(repo.beans, [_stored]);
      expect(repo.bags, unorderedEquals([_bagOne, _bagTwo]));
    });

    testWidgets('tells you if deleting fails and keeps the bean', (
      tester,
    ) async {
      final repo = _FailingDeleteRepository();
      await _open(tester, repo);

      await _delete(tester);

      expect(find.text('Could not delete the bean.'), findsOneWidget);
      expect(find.text('Bean deleted'), findsNothing);
      expect(repo.beans, [_stored]);
      expect(repo.bags, [_bagOne]);
    });
  });
}
