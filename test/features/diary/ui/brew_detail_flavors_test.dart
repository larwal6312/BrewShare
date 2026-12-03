import 'package:brewshare/features/teas/data/tea_providers.dart';

import '../../../helpers/fake_tea_repository.dart';

import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:brewshare/features/diary/ui/brew_detail_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';

Future<void> _pump(WidgetTester tester, List<FlavorTag> flavors) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        brewRepositoryProvider.overrideWithValue(
          FakeBrewRepository([
            Brew(
              id: 's',
              brewedAt: DateTime(2026, 12, 1, 8),
              doseG: 18,
              details: EspressoDetails(yieldG: 36),
              flavors: flavors,
            ),
          ]),
        ),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
      ],
      child: const MaterialApp(home: BrewDetailScreen(brewId: 's')),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('shows a chip for each flavor, in order', (tester) async {
    await _pump(tester, const [
      FlavorTag.citrus,
      FlavorTag.stoneFruit,
      FlavorTag.honey,
    ]);

    expect(find.text('Flavors'), findsOneWidget);
    final chips = tester.widgetList<Chip>(find.byType(Chip)).toList();
    expect(chips.map((c) => (c.label as Text).data), [
      'Citrus',
      'Stone fruit',
      'Honey',
    ]);
  });

  testWidgets('shows nothing when there are no flavors', (tester) async {
    await _pump(tester, const []);

    expect(find.text('Flavors'), findsNothing);
    expect(find.byType(Chip), findsNothing);
  });

  testWidgets('many flavors wrap instead of overflowing', (tester) async {
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(tester, FlavorTag.values);

    expect(tester.takeException(), isNull);
    expect(find.byType(Chip), findsNWidgets(FlavorTag.values.length));
  });
}
