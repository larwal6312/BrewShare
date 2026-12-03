import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:brewshare/features/diary/ui/brew_detail_screen.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/domain/tea_repository.dart';
import 'package:brewshare/features/teas/ui/edit_tea_screen.dart';
import 'package:brewshare/features/teas/ui/tea_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_tea_repository.dart';

const _dhp = Tea(
  id: 't1',
  name: 'Da Hong Pao',
  type: TeaType.oolong,
  vendor: 'Yunnan Sourcing',
  origin: 'Wuyi, China',
  harvestYear: 2024,
);
const _sencha = Tea(id: 't2', name: 'Sencha');

Brew _tea(String id, String teaId, DateTime at, {double dose = 2.5}) => Brew(
  id: id,
  brewedAt: at,
  doseG: dose,
  details: TeaDetails(waterG: 250, steepS: 180),
  teaId: teaId,
);

final _older = _tea('b1', 't1', DateTime(2026, 11, 30, 8));
final _newer = _tea('b2', 't1', DateTime(2026, 12, 2, 16, 5), dose: 5);
final _other = _tea('b3', 't2', DateTime(2026, 12, 1, 9));

/// Opens the tea page on top of a page, so it has somewhere to close to.
Future<void> _open(
  WidgetTester tester,
  TeaRepository teas, {
  FakeBrewRepository? brews,
  String teaId = 't1',
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        teaRepositoryProvider.overrideWithValue(teas),
        brewRepositoryProvider.overrideWithValue(brews ?? FakeBrewRepository()),
        beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TeaScreen(teaId: teaId),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('while loading or failing', () {
    testWidgets('shows a spinner while the teas load', (tester) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            teaRepositoryProvider.overrideWithValue(
              NeverLoadingTeaRepository(),
            ),
            brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
          ],
          child: const MaterialApp(home: TeaScreen(teaId: 't1')),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Tea'), findsOneWidget);
    });

    testWidgets('shows a message when the teas fail to load', (tester) async {
      await _open(tester, FailingTeaRepository());

      expect(find.text('Could not load this tea'), findsOneWidget);
      expect(find.text('Please close and reopen the app.'), findsOneWidget);
    });

    testWidgets('says so when the tea no longer exists', (tester) async {
      await _open(tester, FakeTeaRepository([_sencha]));

      expect(find.text('This tea no longer exists'), findsOneWidget);
      expect(find.text('It may have been deleted.'), findsOneWidget);
    });
  });

  group('the tea', () {
    testWidgets('shows its name, type, vendor, origin and year', (
      tester,
    ) async {
      await _open(tester, FakeTeaRepository([_dhp]));

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Da Hong Pao'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('Oolong · Yunnan Sourcing · Wuyi, China · 2024'),
        findsOneWidget,
      );
    });

    testWidgets('a tea with only a name shows no about line', (tester) async {
      await _open(tester, FakeTeaRepository([_sencha]), teaId: 't2');

      expect(find.text('Sencha'), findsOneWidget);
      expect(find.textContaining(' · '), findsNothing);
    });

    testWidgets('shows changes to the tea straight away', (tester) async {
      final teas = FakeTeaRepository([_dhp]);
      await _open(tester, teas);

      await teas.update(_dhp.copyWith(name: 'Rou Gui'));
      // One frame for the stream to deliver, one to rebuild.
      await tester.pump();
      await tester.pump();

      expect(find.text('Rou Gui'), findsOneWidget);
    });
  });

  group('its brews', () {
    testWidgets('says so when there are none', (tester) async {
      await _open(tester, FakeTeaRepository([_dhp]));

      expect(find.text('Brews'), findsOneWidget);
      expect(find.byKey(const Key('no-brews-note')), findsOneWidget);
      expect(find.text('No brews with this tea yet.'), findsOneWidget);
      expect(find.byType(BrewCard), findsNothing);
    });

    testWidgets('lists only this tea\'s brews, newest first, with dates', (
      tester,
    ) async {
      await _open(
        tester,
        FakeTeaRepository([_dhp, _sencha]),
        brews: FakeBrewRepository([_older, _other, _newer]),
      );

      final shown = tester
          .widgetList<BrewCard>(find.byType(BrewCard))
          .map((c) => c.brew.id);
      expect(shown, ['b2', 'b1']);
      expect(find.text('Dec 2, 2026 · 4:05 PM'), findsOneWidget);
      expect(find.text('Nov 30, 2026 · 8:00 AM'), findsOneWidget);
      expect(find.text('5 g leaf, 250 ml, 3:00'), findsOneWidget);
      expect(find.byKey(const Key('no-brews-note')), findsNothing);
    });

    testWidgets('tapping a brew opens it', (tester) async {
      await _open(
        tester,
        FakeTeaRepository([_dhp]),
        brews: FakeBrewRepository([_older]),
      );

      await tester.tap(find.byType(BrewCard));
      await tester.pumpAndSettle();

      expect(find.byType(BrewDetailScreen), findsOneWidget);
      expect(
        tester.widget<BrewDetailScreen>(find.byType(BrewDetailScreen)).brewId,
        'b1',
      );
    });
  });

  group('editing', () {
    testWidgets('the edit button opens the tea for editing', (tester) async {
      await _open(tester, FakeTeaRepository([_dhp]));

      await tester.tap(find.byKey(const Key('edit-tea-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditTeaScreen), findsOneWidget);
      expect(
        tester.widget<EditTeaScreen>(find.byType(EditTeaScreen)).tea,
        _dhp,
      );
    });

    testWidgets('saving returns here with the changes shown', (tester) async {
      final teas = FakeTeaRepository([_dhp]);
      await _open(tester, teas);

      await tester.tap(find.byKey(const Key('edit-tea-button')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('name-field')), 'Rou Gui');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditTeaScreen), findsNothing);
      expect(find.byType(TeaScreen), findsOneWidget);
      expect(find.text('Rou Gui'), findsOneWidget);
    });

    testWidgets('deleting the tea closes this page too', (tester) async {
      final teas = FakeTeaRepository([_dhp]);
      await _open(tester, teas);

      await tester.tap(find.byKey(const Key('edit-tea-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pumpAndSettle();

      expect(find.byType(EditTeaScreen), findsNothing);
      expect(find.byType(TeaScreen), findsNothing);
      expect(find.text('open'), findsOneWidget);
      expect(teas.teas, isEmpty);
    });

    testWidgets('deleting keeps the tea\'s brews', (tester) async {
      final brews = FakeBrewRepository([_older]);
      await _open(tester, FakeTeaRepository([_dhp]), brews: brews);

      await tester.tap(find.byKey(const Key('edit-tea-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-button')));
      await tester.pumpAndSettle();

      expect(await brews.getAll(), [_older]);
    });
  });
}
