import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/ui/edit_tea_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_tea_repository.dart';

const _stored = Tea(
  id: 't1',
  name: 'Da Hong Pao',
  type: TeaType.oolong,
  vendor: 'Yunnan Sourcing',
  origin: 'Wuyi, China',
  harvestYear: 2024,
);

FakeTeaRepository _repo() => FakeTeaRepository([_stored]);

class _FailingUpdateRepository extends FakeTeaRepository {
  _FailingUpdateRepository() : super([_stored]);

  @override
  Future<void> update(Tea tea) => Future.error(StateError('disk'));
}

class _FailingDeleteRepository extends FakeTeaRepository {
  _FailingDeleteRepository() : super([_stored]);

  @override
  Future<void> delete(String id) => Future.error(StateError('disk'));
}

/// What the screen handed back when it closed, if it did.
bool? _result;

/// Opens the screen on top of a page, so closing it has somewhere to go.
Future<void> _open(WidgetTester tester, FakeTeaRepository repo) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  _result = null;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [teaRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  _result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => const EditTeaScreen(tea: _stored),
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
    testWidgets('shows the tea filled in', (tester) async {
      await _open(tester, _repo());

      expect(find.text('Edit tea'), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);
      expect(_text(tester, 'name-field'), 'Da Hong Pao');
      expect(_text(tester, 'year-field'), '2024');
    });

    testWidgets('saves the changes, keeps the id, shows a message and closes', (
      tester,
    ) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.enterText(find.byKey(const Key('name-field')), 'Rou Gui');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(repo.teas, [_stored.copyWith(name: 'Rou Gui')]);
      expect(find.byType(EditTeaScreen), findsNothing);
      expect(find.text('Changes saved'), findsOneWidget);
      expect(_result, isNull, reason: 'saving is not a delete');
    });

    testWidgets('can clear optional values', (tester) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.enterText(find.byKey(const Key('vendor-field')), '');
      await tester.tap(find.text('Oolong'));
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(repo.teas.single.vendor, isNull);
      expect(repo.teas.single.type, isNull);
      expect(repo.teas.single.origin, 'Wuyi, China');
    });

    testWidgets('invalid input blocks saving and stays open', (tester) async {
      final repo = _repo();
      await _open(tester, repo);

      await tester.enterText(find.byKey(const Key('name-field')), '');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(find.text('Required'), findsOneWidget);
      expect(find.byType(EditTeaScreen), findsOneWidget);
      expect(repo.teas, [_stored]);
    });

    testWidgets('stays open with an error when saving fails', (tester) async {
      await _open(tester, _FailingUpdateRepository());

      await tester.enterText(find.byKey(const Key('name-field')), 'New name');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditTeaScreen), findsOneWidget);
      expect(find.text('Could not save the tea. Try again.'), findsOneWidget);
      expect(_text(tester, 'name-field'), 'New name');
    });
  });

  group('deleting', () {
    testWidgets('removes the tea, closes, and offers Undo', (tester) async {
      final repo = _repo();
      await _open(tester, repo);

      await _delete(tester);

      expect(find.byType(EditTeaScreen), findsNothing);
      expect(repo.teas, isEmpty);
      expect(repo.deletedTeas, [_stored]);
      expect(find.text('Tea deleted'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
    });

    testWidgets('tells the page underneath that the tea is gone', (
      tester,
    ) async {
      await _open(tester, _repo());

      await _delete(tester);

      expect(_result, isTrue);
    });

    testWidgets('Undo brings the tea back unchanged', (tester) async {
      final repo = _repo();
      await _open(tester, repo);
      await _delete(tester);

      await tester.tap(find.text('Undo'));
      await tester.pump();

      expect(repo.teas, [_stored]);
      expect(repo.deletedTeas, isEmpty);
    });

    testWidgets('tells you if deleting fails and keeps the tea', (
      tester,
    ) async {
      final repo = _FailingDeleteRepository();
      await _open(tester, repo);

      await _delete(tester);

      expect(find.text('Could not delete the tea.'), findsOneWidget);
      expect(find.text('Tea deleted'), findsNothing);
      expect(repo.teas, [_stored]);
    });
  });
}
