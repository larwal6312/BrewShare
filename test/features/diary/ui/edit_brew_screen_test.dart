import 'package:brewshare/features/teas/data/tea_providers.dart';

import '../../../helpers/fake_tea_repository.dart';
import '../../../helpers/fake_bean_repository.dart';

import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/diary/ui/edit_brew_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_brew_repository.dart';

final _stored = Brew(
  id: 'a',
  brewedAt: DateTime(2026, 11, 20, 7, 15),
  doseG: 18,
  details: EspressoDetails(yieldG: 36, shotTimeS: 28, pressureBar: 9),
  taste: Taste.sour,
  rating: 6,
  notes: 'Thin',
);

class _FailingUpdateRepository extends FakeBrewRepository {
  _FailingUpdateRepository(super.initial);

  @override
  Future<void> update(Brew brew) => Future.error(StateError('disk'));
}

Future<void> _open(
  WidgetTester tester,
  FakeBrewRepository repo, {
  FakeBeanRepository? beans,
  Brew? brew,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        brewRepositoryProvider.overrideWithValue(repo),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        beanRepositoryProvider.overrideWithValue(beans ?? FakeBeanRepository()),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EditBrewScreen(brew: brew ?? _stored),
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

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

void main() {
  testWidgets('shows the form filled in with a Save changes button', (
    tester,
  ) async {
    await _open(tester, FakeBrewRepository([_stored]));

    expect(find.text('Edit brew'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
    expect(_text(tester, 'dose-field'), '18');
    expect(_text(tester, 'notes-field'), 'Thin');
    expect(find.text('6 / 10'), findsOneWidget);
  });

  testWidgets('saves the changes, keeps the id and time, and closes', (
    tester,
  ) async {
    final repo = FakeBrewRepository([_stored]);
    await _open(tester, repo);

    await tester.enterText(find.byKey(const Key('yield-field')), '40');
    await tester.enterText(find.byKey(const Key('notes-field')), 'Better');
    await tester.tap(find.text('Balanced'));
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    final b = repo.brews.single;
    expect(b.id, 'a');
    expect(b.brewedAt, DateTime(2026, 11, 20, 7, 15));
    expect(b.espresso!.yieldG, 40);
    expect(b.notes, 'Better');
    expect(b.taste, Taste.balanced);
    expect(
      b.espresso!.pressureBar,
      9,
      reason: 'values the form lacks fields for survive',
    );
    expect(find.byType(EditBrewScreen), findsNothing);
  });

  testWidgets('can clear the note', (tester) async {
    final repo = FakeBrewRepository([_stored]);
    await _open(tester, repo);

    await tester.enterText(find.byKey(const Key('notes-field')), '');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(repo.brews.single.notes, isNull);
  });

  testWidgets('invalid input blocks saving and stays open', (tester) async {
    final repo = FakeBrewRepository([_stored]);
    await _open(tester, repo);

    await tester.enterText(find.byKey(const Key('dose-field')), '');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Required'), findsOneWidget);
    expect(find.byType(EditBrewScreen), findsOneWidget);
    expect(repo.brews.single.doseG, 18);
  });

  testWidgets('stays open with an error when saving fails', (tester) async {
    await _open(tester, _FailingUpdateRepository([_stored]));

    await tester.enterText(find.byKey(const Key('dose-field')), '19');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.byType(EditBrewScreen), findsOneWidget);
    expect(find.text('Could not save the brew. Try again.'), findsOneWidget);
    expect(_text(tester, 'dose-field'), '19');
  });

  group('a pour-over', () {
    final pourOver = Brew(
      id: 'p',
      brewedAt: DateTime(2026, 11, 21, 8),
      doseG: 15,
      details: const PourOverDetails(waterG: 250, pours: 3, totalTimeS: 190),
      notes: 'Bright',
    );

    testWidgets('opens on pour-over with its values', (tester) async {
      await _open(tester, FakeBrewRepository([pourOver]), brew: pourOver);

      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('method-pourOver')))
            .selected,
        isTrue,
      );
      expect(_text(tester, 'water-field'), '250');
      expect(_text(tester, 'pours-field'), '3');
      expect(_text(tester, 'total-time-field'), '190');
      expect(find.byKey(const Key('yield-field')), findsNothing);
    });

    testWidgets('saves changes and stays a pour-over', (tester) async {
      final repo = FakeBrewRepository([pourOver]);
      await _open(tester, repo, brew: pourOver);

      await tester.enterText(find.byKey(const Key('water-field')), '300');
      await tester.enterText(find.byKey(const Key('pours-field')), '');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      final b = repo.brews.single;
      expect(b.id, 'p');
      expect(b.brewedAt, DateTime(2026, 11, 21, 8));
      expect(b.details, const PourOverDetails(waterG: 300, totalTimeS: 190));
      expect(b.notes, 'Bright');
      expect(find.byType(EditBrewScreen), findsNothing);
    });
  });
}
