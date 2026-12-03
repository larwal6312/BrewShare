import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';

import '../../helpers/fake_tea_repository.dart';
import '../../helpers/fake_pantry_side_store.dart';

import 'package:brewshare/core/navigation/app_shell.dart';
import 'package:brewshare/features/beans/ui/beans_screen.dart';
import 'package:brewshare/features/diary/ui/diary_screen.dart';
import 'package:brewshare/features/log/ui/log_screen.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';

Future<void> _pump(WidgetTester tester) => tester.pumpWidget(
  ProviderScope(
    overrides: [
      brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
      teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
      pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
      beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
    ],
    child: const MaterialApp(home: AppShell()),
  ),
);

void main() {
  testWidgets('shows three destinations: Diary, Log, Pantry', (tester) async {
    await _pump(tester);

    final bar = find.byType(NavigationBar);
    expect(bar, findsOneWidget);
    expect(
      find.descendant(of: bar, matching: find.text('Diary')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.text('Log')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.text('Pantry')),
      findsOneWidget,
    );
  });

  testWidgets('starts on the Diary tab', (tester) async {
    await _pump(tester);

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(find.byType(LogScreen), findsNothing);
    expect(find.byType(BeansScreen), findsNothing);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
  });

  testWidgets('tapping Log shows the Log screen', (tester) async {
    await _pump(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Log'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LogScreen), findsOneWidget);
    expect(find.byType(DiaryScreen), findsNothing);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
  });

  testWidgets('tapping Pantry shows the beans first', (tester) async {
    await _pump(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Pantry'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BeansScreen), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
  });

  testWidgets('the Pantry tab has a pantry icon', (tester) async {
    await _pump(tester);

    final bar = find.byType(NavigationBar);
    expect(
      find.descendant(of: bar, matching: find.byIcon(Icons.kitchen_outlined)),
      findsOneWidget,
    );
  });

  testWidgets('can switch back to Diary', (tester) async {
    await _pump(tester);
    final bar = find.byType(NavigationBar);

    await tester.tap(find.descendant(of: bar, matching: find.text('Pantry')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: bar, matching: find.text('Diary')));
    await tester.pumpAndSettle();

    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
  });

  testWidgets('tabs keep their state when switching away and back', (
    tester,
  ) async {
    await _pump(tester);
    final bar = find.byType(NavigationBar);

    final before = tester.element(
      find.byType(DiaryScreen, skipOffstage: false),
    );
    await tester.tap(find.descendant(of: bar, matching: find.text('Log')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: bar, matching: find.text('Diary')));
    await tester.pumpAndSettle();
    final after = tester.element(find.byType(DiaryScreen, skipOffstage: false));

    expect(identical(before, after), isTrue);
  });
}
