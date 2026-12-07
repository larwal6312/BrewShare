import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/pantry/data/pantry_side.dart';

import '../../helpers/fake_tea_repository.dart';
import '../../helpers/fake_pantry_side_store.dart';

import 'package:brewshare/app.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/ui/bean_card.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_bean_repository.dart';
import '../../helpers/fake_brew_repository.dart';

import 'package:brewshare/features/guide/data/guide_progress.dart';

import '../../helpers/fake_guide_store.dart';

void main() {
  testWidgets('add a bean from the Pantry tab and see it in the list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final beans = FakeBeanRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          guideStoreProvider.overrideWithValue(FakeGuideStore.allSeen()),
          brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
          teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
          pantrySideStoreProvider.overrideWithValue(FakePantrySideStore()),
          beanRepositoryProvider.overrideWithValue(beans),
          nowProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9, 30)),
          idGeneratorProvider.overrideWithValue(() => 'bean-1'),
        ],
        child: const BrewshareApp(),
      ),
    );
    await tester.pump();

    final nav = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: nav, matching: find.text('Pantry')));
    await tester.pumpAndSettle();
    expect(find.text('No beans yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-bean-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name-field')), 'Guji Natural');
    await tester.enterText(find.byKey(const Key('roaster-field')), 'Onyx');
    await tester.enterText(find.byKey(const Key('origin-field')), 'Ethiopia');
    await tester.tap(find.text('Light'));
    await tester.enterText(find.byKey(const Key('amount-field')), '250');
    await tester.tap(find.byKey(const Key('roast-date-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Back on the list, with the new bean and its freshness and amount.
    expect(find.byType(BeanCard), findsOneWidget);
    for (final text in [
      'Guji Natural',
      'Onyx · Ethiopia',
      'Light',
      'Roasted today',
      '250 g left',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('No beans yet'), findsNothing);
    expect(find.text('Bean saved'), findsOneWidget);
    expect(beans.beans.single.id, 'bean-1');
  });
}
