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
import 'package:brewshare/features/diary/ui/diary_screen.dart';
import 'package:brewshare/features/log/ui/log_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';

import 'package:brewshare/features/guide/data/guide_progress.dart';

import '../../helpers/fake_guide_store.dart';

void main() {
  testWidgets('a shot logged on the Log tab appears in the Diary', (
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
          beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
          nowProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9, 30)),
          idGeneratorProvider.overrideWithValue(() => 'id-${++next}'),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No brews yet'), findsOneWidget);

    final nav = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: nav, matching: find.text('Log')));
    await tester.pumpAndSettle();
    expect(find.byType(LogScreen), findsOneWidget);

    await tester.enterText(find.byKey(const Key('dose-field')), '18');
    await tester.enterText(find.byKey(const Key('yield-field')), '36');
    await tester.enterText(find.byKey(const Key('time-field')), '28');
    await tester.tap(find.text('Balanced'));
    await tester.tap(find.byType(Slider));
    await tester.pump();
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    // Lands on the Diary tab with the new shot listed under Today.
    expect(find.byType(DiaryScreen), findsOneWidget);
    expect(find.byType(LogScreen), findsNothing);
    expect(find.byType(BrewCard), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('18 g in, 36 g out, 28 s'), findsOneWidget);
    expect(find.text('1:2.0 · Balanced'), findsOneWidget);
    expect(find.text('5.5'), findsOneWidget);
    expect(find.text('No brews yet'), findsNothing);

    // The form is empty again when you go back to Log.
    await tester.tap(find.descendant(of: nav, matching: find.text('Log')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('dose-field')))
          .controller!
          .text,
      isEmpty,
    );
  });
}
