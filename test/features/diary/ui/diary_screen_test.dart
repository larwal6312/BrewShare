import '../../../helpers/fake_bean_repository.dart';

import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew_repository.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:brewshare/features/diary/ui/diary_screen.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_tea_repository.dart';

final _now = DateTime(2026, 12, 1, 15);

Future<void> _pump(
  WidgetTester tester,
  BrewRepository repo, {
  FakeBeanRepository? beans,
  FakeTeaRepository? teas,
}) {
  return tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        brewRepositoryProvider.overrideWithValue(repo),
        beanRepositoryProvider.overrideWithValue(beans ?? FakeBeanRepository()),
        teaRepositoryProvider.overrideWithValue(teas ?? FakeTeaRepository()),
        nowProvider.overrideWithValue(() => _now),
      ],
      child: const MaterialApp(home: DiaryScreen()),
    ),
  );
}

Brew _brew(String id, DateTime at, {Taste? taste}) => Brew(
  id: id,
  brewedAt: at,
  doseG: 18,
  details: EspressoDetails(yieldG: 36),
  taste: taste,
);

void main() {
  testWidgets('shows the title and the empty state when there are no brews', (
    tester,
  ) async {
    await _pump(tester, FakeBrewRepository());
    await tester.pump();

    expect(find.text('Your diary'), findsOneWidget);
    expect(find.text('No brews yet'), findsOneWidget);
    expect(find.text('Tap Log to record your first brew.'), findsOneWidget);
    expect(find.byType(BrewCard), findsNothing);
  });

  testWidgets('shows each brew in its own method', (tester) async {
    await _pump(
      tester,
      FakeBrewRepository([
        _brew('shot', DateTime(2026, 12, 1, 8)),
        Brew(
          id: 'pour',
          brewedAt: DateTime(2026, 12, 1, 9),
          doseG: 15,
          details: const PourOverDetails(waterG: 250),
        ),
      ]),
    );
    await tester.pump();

    expect(find.text('Pour-over'), findsOneWidget);
    expect(find.text('Espresso'), findsOneWidget);
    expect(find.text('15 g coffee, 250 g water'), findsOneWidget);
    expect(find.text('18 g in, 36 g out'), findsOneWidget);
  });

  testWidgets('shows a spinner while loading', (tester) async {
    await _pump(tester, NeverLoadingBrewRepository());
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No brews yet'), findsNothing);
  });

  testWidgets('shows a message when loading fails', (tester) async {
    await _pump(tester, FailingBrewRepository());
    await tester.pump();

    expect(find.text('Could not load your diary'), findsOneWidget);
    expect(find.byType(BrewCard), findsNothing);
  });

  testWidgets('shows brews as cards grouped under day headings', (
    tester,
  ) async {
    await _pump(
      tester,
      FakeBrewRepository([
        _brew('t1', DateTime(2026, 12, 1, 8), taste: Taste.balanced),
        _brew('y1', DateTime(2026, 11, 30, 8)),
        _brew('o1', DateTime(2026, 11, 20, 8)),
      ]),
    );
    await tester.pump();

    expect(find.byType(BrewCard), findsNWidgets(3));
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Nov 20'), findsOneWidget);
    expect(find.text('No brews yet'), findsNothing);
  });

  testWidgets('puts the newest day first', (tester) async {
    await _pump(
      tester,
      FakeBrewRepository([
        _brew('o1', DateTime(2026, 11, 20, 8)),
        _brew('t1', DateTime(2026, 12, 1, 8)),
      ]),
    );
    await tester.pump();

    final today = tester.getTopLeft(find.text('Today')).dy;
    final older = tester.getTopLeft(find.text('Nov 20')).dy;
    expect(today, lessThan(older));
  });

  testWidgets('updates live when a brew is added', (tester) async {
    final repo = FakeBrewRepository();
    await _pump(tester, repo);
    await tester.pump();
    expect(find.byType(BrewCard), findsNothing);

    await repo.add(_brew('new', DateTime(2026, 12, 1, 9)));
    await tester.pump();

    expect(find.byType(BrewCard), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('updates live when the last brew is deleted', (tester) async {
    final repo = FakeBrewRepository([_brew('a', DateTime(2026, 12, 1, 9))]);
    await _pump(tester, repo);
    await tester.pump();
    expect(find.byType(BrewCard), findsOneWidget);

    await repo.delete('a');
    await tester.pump();

    expect(find.byType(BrewCard), findsNothing);
    expect(find.text('No brews yet'), findsOneWidget);
  });

  group('bean names', () {
    testWidgets('a shot with a bean shows the bean name as its title', (
      tester,
    ) async {
      await _pump(
        tester,
        FakeBrewRepository([
          Brew(
            id: 'a',
            brewedAt: DateTime(2026, 12, 1, 8),
            doseG: 18,
            details: EspressoDetails(yieldG: 36),
            beanId: 'guji',
          ),
        ]),
        beans: FakeBeanRepository([
          const Bean(id: 'guji', name: 'Guji Natural'),
        ]),
      );
      await tester.pump();

      expect(find.text('Guji Natural'), findsOneWidget);
      expect(find.text('Espresso · 1:2.0'), findsOneWidget);
    });

    testWidgets('a shot without a bean is still titled Espresso', (
      tester,
    ) async {
      await _pump(
        tester,
        FakeBrewRepository([_brew('a', DateTime(2026, 12, 1, 8))]),
      );
      await tester.pump();

      expect(find.text('Espresso'), findsOneWidget);
    });

    testWidgets('a shot whose bean was deleted falls back to Espresso', (
      tester,
    ) async {
      await _pump(
        tester,
        FakeBrewRepository([
          Brew(
            id: 'a',
            brewedAt: DateTime(2026, 12, 1, 8),
            doseG: 18,
            details: EspressoDetails(yieldG: 36),
            beanId: 'gone',
          ),
        ]),
        beans: FakeBeanRepository([const Bean(id: 'other', name: 'Other')]),
      );
      await tester.pump();

      expect(find.text('Espresso'), findsOneWidget);
      expect(find.text('Other'), findsNothing);
    });

    testWidgets('the name appears when the bean arrives or is renamed', (
      tester,
    ) async {
      final beans = FakeBeanRepository([const Bean(id: 'guji', name: 'Guji')]);
      await _pump(
        tester,
        FakeBrewRepository([
          Brew(
            id: 'a',
            brewedAt: DateTime(2026, 12, 1, 8),
            doseG: 18,
            details: EspressoDetails(yieldG: 36),
            beanId: 'guji',
          ),
        ]),
        beans: beans,
      );
      await tester.pump();
      expect(find.text('Guji'), findsOneWidget);

      await beans.update(const Bean(id: 'guji', name: 'Guji Washed'));
      await tester.pump();

      expect(find.text('Guji Washed'), findsOneWidget);
      expect(find.text('Guji'), findsNothing);
    });
  });

  group('tea names', () {
    Brew teaBrew({String? teaId, List<TeaAddition> additions = const []}) =>
        Brew(
          id: 'a',
          brewedAt: DateTime(2026, 12, 1, 8),
          doseG: 2.5,
          details: TeaDetails(waterG: 250, steepS: 240, additions: additions),
          teaId: teaId,
        );

    testWidgets('a tea shows the tea name as its title', (tester) async {
      await _pump(
        tester,
        FakeBrewRepository([teaBrew(teaId: 'assam')]),
        teas: FakeTeaRepository([const Tea(id: 'assam', name: 'Assam')]),
      );
      await tester.pump();

      expect(find.text('Assam'), findsOneWidget);
      expect(find.text('Tea · 1:100.0'), findsOneWidget);
    });

    testWidgets('a tea without a tea is titled Tea', (tester) async {
      await _pump(tester, FakeBrewRepository([teaBrew()]));
      await tester.pump();

      expect(find.text('Tea'), findsOneWidget);
      expect(find.text('1:100.0'), findsOneWidget);
    });

    testWidgets('a tea whose tea was deleted falls back to Tea', (
      tester,
    ) async {
      await _pump(
        tester,
        FakeBrewRepository([teaBrew(teaId: 'gone')]),
        teas: FakeTeaRepository([const Tea(id: 'other', name: 'Other')]),
      );
      await tester.pump();

      expect(find.text('Tea'), findsOneWidget);
      expect(find.text('Other'), findsNothing);
    });

    testWidgets('shows what was added', (tester) async {
      await _pump(
        tester,
        FakeBrewRepository([
          teaBrew(additions: const [TeaAddition.milk, TeaAddition.honey]),
        ]),
      );
      await tester.pump();

      expect(
        find.text('2.5 g leaf, 250 ml, 4:00, with milk and honey'),
        findsOneWidget,
      );
    });

    testWidgets('the name follows a renamed tea', (tester) async {
      final teas = FakeTeaRepository([const Tea(id: 'assam', name: 'Assam')]);
      await _pump(
        tester,
        FakeBrewRepository([teaBrew(teaId: 'assam')]),
        teas: teas,
      );
      await tester.pump();

      await teas.update(const Tea(id: 'assam', name: 'Assam Breakfast'));
      await tester.pump();

      expect(find.text('Assam Breakfast'), findsOneWidget);
      expect(find.text('Assam'), findsNothing);
    });
  });
}
