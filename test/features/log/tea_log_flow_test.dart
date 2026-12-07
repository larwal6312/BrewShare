import 'package:brewshare/app.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:brewshare/features/diary/ui/diary_screen.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';
import '../../helpers/fake_pantry_side_store.dart';
import '../../helpers/fake_tea_repository.dart';
import '../../helpers/method_picker.dart';

import 'package:brewshare/features/guide/data/guide_progress.dart';

import '../../helpers/fake_guide_store.dart';

void main() {
  testWidgets('add a tea, log it on the Log tab, see it in the Diary', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final brews = FakeBrewRepository();
    var next = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(brews),
          teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
          nowProvider.overrideWithValue(() => DateTime(2026, 12, 3, 16)),
          idGeneratorProvider.overrideWithValue(() => 'id-${++next}'),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();
    final nav = find.byType(NavigationBar);

    // Add the tea in the Pantry.
    await tester.tap(find.descendant(of: nav, matching: find.text('Pantry')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pantry-tea')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-tea-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name-field')), 'Assam');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    // Log it.
    await tester.tap(find.descendant(of: nav, matching: find.text('Log')));
    await tester.pumpAndSettle();
    await pickMethod(tester, 'tea');
    await tester.tap(find.byKey(const Key('tea-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assam').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('dose-field')), '2.5');
    await tester.enterText(find.byKey(const Key('tea-water-field')), '250');
    await tester.enterText(find.byKey(const Key('steep-field')), '240');
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Milk'));
    await tester.tap(find.widgetWithText(FilterChip, 'Milk'));
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Strong'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Strong'));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('save-button')));
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    // Lands on the Diary with the tea listed.
    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(find.byType(BrewCard), findsOneWidget);
    // Changed in tea step 10: the tea's name is the title, and the card
    // says what was added.
    expect(
      find.descendant(of: find.byType(BrewCard), matching: find.text('Assam')),
      findsOneWidget,
    );
    expect(find.text('2.5 g leaf, 250 ml, 4:00, with milk'), findsOneWidget);
    expect(find.text('Tea · 1:100.0 · Strong'), findsOneWidget);

    final saved = (await brews.getAll()).single;
    expect(saved.teaId, 'id-1');
    expect(saved.taste, Taste.strong);
    expect(
      saved.details,
      const TeaDetails(waterG: 250, steepS: 240, additions: [TeaAddition.milk]),
    );
  });
}
