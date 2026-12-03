import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/ui/add_tea_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_tea_repository.dart';

class _FailingAddRepository extends FakeTeaRepository {
  @override
  Future<void> add(Tea tea) => Future.error(StateError('disk'));
}

Future<void> _open(WidgetTester tester, FakeTeaRepository repo) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        teaRepositoryProvider.overrideWithValue(repo),
        idGeneratorProvider.overrideWithValue(() => 'new-tea'),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AddTeaScreen()),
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
  testWidgets('shows the form with a Save tea button', (tester) async {
    await _open(tester, FakeTeaRepository());

    expect(find.text('Add tea'), findsOneWidget);
    expect(find.text('Save tea'), findsOneWidget);
  });

  testWidgets('saves the tea, shows a message and closes', (tester) async {
    final repo = FakeTeaRepository();
    await _open(tester, repo);

    await tester.enterText(find.byKey(const Key('name-field')), 'Sencha');
    await tester.tap(find.text('Green'));
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.teas, [
      const Tea(id: 'new-tea', name: 'Sencha', type: TeaType.green),
    ]);
    expect(find.byType(AddTeaScreen), findsNothing);
    expect(find.text('Tea saved'), findsOneWidget);
  });

  testWidgets('stays open when the form is not valid', (tester) async {
    final repo = FakeTeaRepository();
    await _open(tester, repo);

    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.byType(AddTeaScreen), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    expect(repo.teas, isEmpty);
  });

  testWidgets('stays open with an error when saving fails', (tester) async {
    await _open(tester, _FailingAddRepository());

    await tester.enterText(find.byKey(const Key('name-field')), 'Sencha');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.byType(AddTeaScreen), findsOneWidget);
    expect(find.text('Could not save the tea. Try again.'), findsOneWidget);
    expect(find.text('Tea saved'), findsNothing);
  });
}
