import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/domain/tea_repository.dart';
import 'package:brewshare/features/teas/ui/add_tea_screen.dart';
import 'package:brewshare/features/teas/ui/tea_card.dart';
import 'package:brewshare/features/teas/ui/tea_screen.dart';
import 'package:brewshare/features/teas/ui/teas_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_tea_repository.dart';

Future<void> _pump(
  WidgetTester tester,
  TeaRepository repo, {
  PreferredSizeWidget? bottom,
  bool brews = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        teaRepositoryProvider.overrideWithValue(repo),
        // The tea page lists brews, so opening one needs a brew store.
        if (brews)
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
      ],
      child: MaterialApp(home: TeasScreen(bottom: bottom)),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows the title and the empty state', (tester) async {
    await _pump(tester, FakeTeaRepository());

    expect(find.text('Your teas'), findsOneWidget);
    expect(find.text('No teas yet'), findsOneWidget);
    expect(
      find.text('Add the tea you are drinking, then pick it when you log.'),
      findsOneWidget,
    );
    expect(find.byType(TeaCard), findsNothing);
  });

  testWidgets('shows a spinner while loading', (tester) async {
    await _pump(tester, NeverLoadingTeaRepository());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No teas yet'), findsNothing);
  });

  testWidgets('shows a message when loading fails', (tester) async {
    await _pump(tester, FailingTeaRepository());

    expect(find.text('Could not load your teas'), findsOneWidget);
    expect(find.text('Please close and reopen the app.'), findsOneWidget);
  });

  testWidgets('lists every tea by name', (tester) async {
    await _pump(
      tester,
      FakeTeaRepository(const [
        Tea(id: '1', name: 'Sencha', type: TeaType.green),
        Tea(id: '2', name: 'Assam', type: TeaType.black),
        Tea(id: '3', name: 'Da Hong Pao', type: TeaType.oolong),
      ]),
    );

    final names = tester
        .widgetList<TeaCard>(find.byType(TeaCard))
        .map((c) => c.tea.name);
    expect(names, ['Assam', 'Da Hong Pao', 'Sencha']);
    expect(find.text('No teas yet'), findsNothing);
  });

  testWidgets('a new tea shows up in the list', (tester) async {
    final repo = FakeTeaRepository();
    await _pump(tester, repo);

    await repo.add(const Tea(id: 't', name: 'Sencha'));
    await tester.pump();

    expect(find.text('Sencha'), findsOneWidget);
    expect(find.text('No teas yet'), findsNothing);
  });

  testWidgets('the Add tea button opens the add screen', (tester) async {
    await _pump(tester, FakeTeaRepository());

    expect(find.text('Add tea'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add-tea-button')));
    await tester.pumpAndSettle();

    expect(find.byType(AddTeaScreen), findsOneWidget);
  });

  testWidgets('tapping a tea opens its page', (tester) async {
    await _pump(
      tester,
      FakeTeaRepository(const [
        Tea(id: '1', name: 'Sencha'),
        Tea(id: '2', name: 'Assam'),
      ]),
      brews: true,
    );

    await tester.tap(find.text('Sencha'));
    await tester.pumpAndSettle();

    expect(find.byType(TeaScreen), findsOneWidget);
    expect(tester.widget<TeaScreen>(find.byType(TeaScreen)).teaId, '1');
  });

  testWidgets('shows what it is given under the title', (tester) async {
    await _pump(
      tester,
      FakeTeaRepository(),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(20),
        child: Text('under the title'),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('under the title'),
      ),
      findsOneWidget,
    );
  });
}
