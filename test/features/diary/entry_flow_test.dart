import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';

import '../../helpers/fake_tea_repository.dart';
import '../../helpers/fake_pantry_side_store.dart';

import 'package:brewshare/app.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:brewshare/features/diary/ui/brew_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';

import 'package:brewshare/features/guide/data/guide_progress.dart';

import '../../helpers/fake_guide_store.dart';

void main() {
  testWidgets('log, open, edit, delete and undo a shot', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = FakeBrewRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(repo),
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

    // Log a shot with a note.
    final nav = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: nav, matching: find.text('Log')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('dose-field')), '18');
    await tester.enterText(find.byKey(const Key('yield-field')), '36');
    await tester.enterText(
      find.byKey(const Key('notes-field')),
      'Bright and sweet',
    );
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();
    expect(find.byType(BrewCard), findsOneWidget);

    // Open it: the note that the card does not show is on the detail screen.
    await tester.tap(find.byType(BrewCard));
    await tester.pumpAndSettle();
    expect(find.byType(BrewDetailScreen), findsOneWidget);
    expect(find.text('Bright and sweet'), findsOneWidget);
    expect(find.text('18 g'), findsOneWidget);

    // Edit it.
    await tester.tap(find.byKey(const Key('edit-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('dose-field')), '19');
    await tester.enterText(
      find.byKey(const Key('notes-field')),
      'Bright, sweet, long',
    );
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BrewDetailScreen), findsOneWidget);
    expect(find.text('19 g'), findsOneWidget);
    expect(find.text('Bright, sweet, long'), findsOneWidget);

    // The Diary shows the edit too.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('19 g in, 36 g out'), findsOneWidget);

    // Delete it, then undo.
    await tester.tap(find.byType(BrewCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('No brews yet'), findsOneWidget);
    expect(find.text('Brew deleted'), findsOneWidget);

    // Let the message finish sliding in before tapping it.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BrewCard), findsOneWidget);
    expect(find.text('19 g in, 36 g out'), findsOneWidget);
  });
}
