import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';

import '../../helpers/fake_tea_repository.dart';
import '../../helpers/fake_pantry_side_store.dart';

import 'package:brewshare/app.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';

import 'package:brewshare/features/guide/data/guide_progress.dart';

import '../../helpers/fake_guide_store.dart';

void main() {
  testWidgets('a shot uses up the bag, and edits, deletes and undo follow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var next = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
          teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          beanRepositoryProvider.overrideWithValue(
            FakeBeanRepository(
              [const Bean(id: 'guji', name: 'Guji Natural')],
              [
                Bag(
                  id: 'guji-bag',
                  beanId: 'guji',
                  addedAt: DateTime(2026, 11, 22),
                  sizeG: 250,
                ),
              ],
            ),
          ),
          nowProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9, 30)),
          idGeneratorProvider.overrideWithValue(() => 'shot-${++next}'),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();

    Future<void> openTab(String label) async {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> settle() async {
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    // A full bag to begin with.
    await openTab('Pantry');
    expect(find.text('250 g left'), findsOneWidget);

    // Log an 18 g shot on that bean.
    await openTab('Log');
    await tester.enterText(find.byKey(const Key('dose-field')), '18');
    await tester.enterText(find.byKey(const Key('yield-field')), '36');
    await tester.tap(find.byKey(const Key('bean-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guji Natural').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-button')));
    await settle();

    // The Diary card is titled with the bean, and the bag is 18 g lighter.
    expect(find.byType(BrewCard), findsOneWidget);
    expect(find.text('Guji Natural'), findsOneWidget);
    await openTab('Pantry');
    expect(find.text('232 g left'), findsOneWidget);

    // Editing the dose changes what is left.
    await openTab('Diary');
    await tester.tap(find.byType(BrewCard));
    await tester.pumpAndSettle();
    expect(find.text('Bean'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('dose-field')), '20');
    await tester.tap(find.byKey(const Key('save-button')));
    await settle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openTab('Pantry');
    expect(find.text('230 g left'), findsOneWidget);

    // Deleting the shot gives the grams back; Undo takes them again.
    await openTab('Diary');
    await tester.tap(find.byType(BrewCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-button')));
    await settle();
    await tester.pump(const Duration(milliseconds: 500));
    await openTab('Pantry');
    expect(find.text('250 g left'), findsOneWidget);

    await openTab('Diary');
    await tester.tap(find.text('Undo'));
    await settle();
    await openTab('Pantry');
    expect(find.text('230 g left'), findsOneWidget);
  });

  testWidgets('with no beans at all, logging still works', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final brews = FakeBrewRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(brews),
          teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
          nowProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9, 30)),
          idGeneratorProvider.overrideWithValue(() => 'shot-1'),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Log'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('No beans yet. Add one in the Pantry tab.'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('dose-field')), '18');
    await tester.enterText(find.byKey(const Key('yield-field')), '36');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(brews.brews.single.beanId, isNull);
    expect(find.byType(BrewCard), findsOneWidget);
    expect(find.text('Espresso'), findsOneWidget);
  });
}
