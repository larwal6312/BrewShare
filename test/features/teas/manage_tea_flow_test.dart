import 'package:brewshare/app.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/ui/tea_card.dart';
import 'package:brewshare/features/teas/ui/tea_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';
import '../../helpers/fake_pantry_side_store.dart';
import '../../helpers/fake_tea_repository.dart';

import 'package:brewshare/features/guide/data/guide_progress.dart';

import '../../helpers/fake_guide_store.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, FakeTeaRepository teas) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var next = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
          teaRepositoryProvider.overrideWithValue(teas),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          nowProvider.overrideWithValue(() => DateTime(2026, 12, 3, 9)),
          idGeneratorProvider.overrideWithValue(() => 'id-${++next}'),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();
  }

  Future<void> openTeas(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Pantry'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pantry-tea')));
    await tester.pumpAndSettle();
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('add, rename, delete and undo a tea', (tester) async {
    final teas = FakeTeaRepository();
    await pumpApp(tester, teas);
    await openTeas(tester);

    // Add a tea with a typo in the name.
    await tester.tap(find.byKey(const Key('add-tea-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name-field')), 'Da Hong Poa');
    await tester.tap(find.text('Oolong'));
    await tester.enterText(find.byKey(const Key('vendor-field')), 'Yunnan');
    await tester.enterText(find.byKey(const Key('year-field')), '2024');
    await tester.tap(find.byKey(const Key('save-button')));
    await settle(tester);

    expect(find.text('Tea saved'), findsOneWidget);
    expect(find.byType(TeaCard), findsOneWidget);
    expect(find.text('Da Hong Poa'), findsOneWidget);
    expect(find.text('Yunnan · 2024'), findsOneWidget);

    // Open it and fix the name.
    await tester.tap(find.byType(TeaCard));
    await tester.pumpAndSettle();
    expect(find.byType(TeaScreen), findsOneWidget);
    expect(find.text('Oolong · Yunnan · 2024'), findsOneWidget);

    await tester.tap(find.byKey(const Key('edit-tea-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name-field')), 'Da Hong Pao');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.byType(TeaScreen), findsOneWidget);
    expect(find.text('Da Hong Pao'), findsOneWidget);

    // Delete it: both pages close, back to the list, with Undo.
    await tester.tap(find.byKey(const Key('edit-tea-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-button')));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(TeaScreen), findsNothing);
    expect(find.text('Your teas'), findsOneWidget);
    expect(find.text('No teas yet'), findsOneWidget);
    expect(find.text('Tea deleted'), findsOneWidget);

    // Undo brings it back.
    await tester.tap(find.text('Undo'));
    await settle(tester);

    expect(teas.teas, [
      const Tea(
        id: 'id-1',
        name: 'Da Hong Pao',
        type: TeaType.oolong,
        vendor: 'Yunnan',
        harvestYear: 2024,
      ),
    ]);
    expect(find.text('Da Hong Pao'), findsOneWidget);
  });
}
