import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/ui/beans_screen.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';
import 'package:brewshare/features/pantry/ui/pantry_screen.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/ui/teas_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_pantry_side_store.dart';
import '../../../helpers/fake_tea_repository.dart';

late FakePantrySideStore _store;

Future<void> _pump(WidgetTester tester, {DrinkKind? saved}) async {
  _store = FakePantrySideStore(saved);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        pantrySideStoreProvider.overrideWithValue(_store),
        beanRepositoryProvider.overrideWithValue(
          FakeBeanRepository(const [Bean(id: 'b', name: 'Guji Natural')]),
        ),
        brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
        teaRepositoryProvider.overrideWithValue(
          FakeTeaRepository(const [Tea(id: 't', name: 'Sencha')]),
        ),
        nowProvider.overrideWithValue(() => DateTime(2026, 12, 3)),
      ],
      child: const MaterialApp(home: PantryScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

SegmentedButton<DrinkKind> _switch(WidgetTester tester) => tester
    .widget<SegmentedButton<DrinkKind>>(find.byKey(const Key('pantry-switch')));

void main() {
  testWidgets('opens on the beans, with Coffee chosen', (tester) async {
    await _pump(tester);

    expect(find.byType(BeansScreen), findsOneWidget);
    expect(find.byType(TeasScreen), findsNothing);
    expect(find.text('Your beans'), findsOneWidget);
    expect(find.text('Guji Natural'), findsOneWidget);
    expect(_switch(tester).selected, {DrinkKind.coffee});
  });

  testWidgets('the switch sits under the title, with both sides', (
    tester,
  ) async {
    await _pump(tester);

    final bar = find.byType(AppBar);
    expect(
      find.descendant(
        of: bar,
        matching: find.byKey(const Key('pantry-switch')),
      ),
      findsOneWidget,
    );
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Tea'), findsOneWidget);
    expect(_switch(tester).showSelectedIcon, isFalse);
  });

  testWidgets('Tea shows the teas, and the switch stays', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('pantry-tea')));
    await tester.pumpAndSettle();

    expect(find.byType(TeasScreen), findsOneWidget);
    expect(find.byType(BeansScreen), findsNothing);
    expect(find.text('Your teas'), findsOneWidget);
    expect(find.text('Sencha'), findsOneWidget);
    expect(_switch(tester).selected, {DrinkKind.tea});
  });

  testWidgets('Coffee goes back to the beans', (tester) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('pantry-tea')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('pantry-coffee')));
    await tester.pumpAndSettle();

    expect(find.byType(BeansScreen), findsOneWidget);
    expect(find.text('Guji Natural'), findsOneWidget);
  });

  testWidgets('the side chosen is saved for next time', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('pantry-tea')));
    await tester.pumpAndSettle();

    expect(_store.saves, [DrinkKind.tea]);
  });

  testWidgets('opens on tea when tea was shown last time', (tester) async {
    await _pump(tester, saved: DrinkKind.tea);

    expect(find.byType(TeasScreen), findsOneWidget);
    expect(_switch(tester).selected, {DrinkKind.tea});
  });

  testWidgets('the tea side has no Add bean button', (tester) async {
    await _pump(tester, saved: DrinkKind.tea);

    expect(find.byKey(const Key('add-bean-button')), findsNothing);
  });
}
