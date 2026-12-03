import 'package:brewshare/features/teas/data/tea_providers.dart';

import '../../../helpers/fake_tea_repository.dart';
import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_bean_repository.dart';

import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/log/ui/brew_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 1, 9, 30);

final _stored = Brew(
  id: 'stored-id',
  brewedAt: DateTime(2026, 11, 20, 7, 15),
  doseG: 18,
  details: EspressoDetails(
    yieldG: 37.25,
    shotTimeS: 28,
    pressureBar: 9,
    preinfusionS: 6,
  ),
  grindSetting: '14',
  waterTempC: 93.5,
  rating: 8.5,
  taste: Taste.balanced,
  notes: 'Sweet, caramel',
);

late List<Brew> _submitted;

Future<void> _pump(
  WidgetTester tester, {
  Brew? initial,
  bool resetAfterSubmit = false,
  Future<void> Function(Brew)? onSubmit,
  FakeBeanRepository? beans,
  FakeBrewRepository? brews,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  _submitted = [];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        nowProvider.overrideWithValue(() => _now),
        idGeneratorProvider.overrideWithValue(() => 'new-id'),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        beanRepositoryProvider.overrideWithValue(beans ?? FakeBeanRepository()),
        brewRepositoryProvider.overrideWithValue(brews ?? FakeBrewRepository()),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: BrewForm(
            initial: initial,
            submitLabel: initial == null ? 'Save brew' : 'Save changes',
            resetAfterSubmit: resetAfterSubmit,
            onSubmit: onSubmit ?? (b) async => _submitted.add(b),
          ),
        ),
      ),
    ),
  );
}

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

Future<void> _type(WidgetTester tester, String key, String text) =>
    tester.enterText(find.byKey(Key(key)), text);

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
  // Saving waits for the shots and bags to load, which takes a frame or two.
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

bool _chipSelected(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  group('new brew', () {
    testWidgets('starts empty with the given button label', (tester) async {
      await _pump(tester);

      for (final key in [
        'dose-field',
        'yield-field',
        'temp-field',
        'grind-field',
        'time-field',
        'notes-field',
      ]) {
        expect(_text(tester, key), isEmpty, reason: key);
      }
      expect(find.text('Save brew'), findsOneWidget);
      expect(find.text('Not rated'), findsOneWidget);
    });

    testWidgets('submits a brew with a new id and the current time', (
      tester,
    ) async {
      await _pump(tester);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _submit(tester);

      expect(_submitted, [
        Brew(
          id: 'new-id',
          brewedAt: _now,
          doseG: 18,
          details: EspressoDetails(yieldG: 36),
        ),
      ]);
    });

    testWidgets('keeps the values after submitting by default', (tester) async {
      await _pump(tester);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _submit(tester);

      expect(_text(tester, 'dose-field'), '18');
    });

    testWidgets('clears itself after submitting when asked to', (tester) async {
      await _pump(tester, resetAfterSubmit: true);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await tester.tap(find.text('Sour'));
      await _submit(tester);

      expect(_text(tester, 'dose-field'), isEmpty);
      expect(_chipSelected(tester, 'Sour'), isFalse);
    });
  });

  group('editing', () {
    testWidgets('fills every field from the stored brew', (tester) async {
      await _pump(tester, initial: _stored);

      expect(_text(tester, 'dose-field'), '18');
      expect(_text(tester, 'yield-field'), '37.25');
      expect(_text(tester, 'temp-field'), '93.5');
      expect(_text(tester, 'grind-field'), '14');
      expect(_text(tester, 'time-field'), '28');
      expect(_text(tester, 'notes-field'), 'Sweet, caramel');
      expect(_chipSelected(tester, 'Balanced'), isTrue);
      expect(find.text('8.5 / 10'), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);
    });

    testWidgets('shows the ratio straight away', (tester) async {
      await _pump(tester, initial: _stored);

      final ratio = tester.widget<Text>(find.byKey(const Key('ratio-text')));
      expect(ratio.data, '1:2.1');
    });

    testWidgets('leaves fields empty for values the brew does not have', (
      tester,
    ) async {
      await _pump(
        tester,
        initial: Brew(
          id: 'a',
          brewedAt: _now,
          doseG: 18,
          details: EspressoDetails(yieldG: 36),
        ),
      );

      for (final key in [
        'temp-field',
        'grind-field',
        'time-field',
        'notes-field',
      ]) {
        expect(_text(tester, key), isEmpty, reason: key);
      }
      expect(find.text('Not rated'), findsOneWidget);
    });

    testWidgets('submitting unchanged hands back an equal brew', (
      tester,
    ) async {
      await _pump(tester, initial: _stored);

      await _submit(tester);

      expect(_submitted, [_stored]);
    });

    testWidgets('keeps the original id and time, not new ones', (tester) async {
      await _pump(tester, initial: _stored);

      await _type(tester, 'dose-field', '19');
      await _submit(tester);

      expect(_submitted.single.id, 'stored-id');
      expect(_submitted.single.brewedAt, DateTime(2026, 11, 20, 7, 15));
      expect(_submitted.single.doseG, 19);
    });

    testWidgets(
      'keeps pressure and pre-infusion, which the form has no fields for',
      (tester) async {
        await _pump(tester, initial: _stored);

        await _type(tester, 'dose-field', '19');
        await _submit(tester);

        expect(_submitted.single.espresso!.pressureBar, 9);
        expect(_submitted.single.espresso!.preinfusionS, 6);
      },
    );

    testWidgets('saves changed values', (tester) async {
      await _pump(tester, initial: _stored);

      await _type(tester, 'yield-field', '40');
      await _type(tester, 'grind-field', '12');
      await _type(tester, 'time-field', '31');
      await tester.tap(find.text('Sour'));
      await _submit(tester);

      final b = _submitted.single;
      expect(b.espresso!.yieldG, 40);
      expect(b.grindSetting, '12');
      expect(b.espresso!.shotTimeS, 31);
      expect(b.taste, Taste.sour);
    });

    testWidgets('emptying an optional field clears it', (tester) async {
      await _pump(tester, initial: _stored);

      await _type(tester, 'temp-field', '');
      await _type(tester, 'grind-field', '');
      await _type(tester, 'time-field', '');
      await _type(tester, 'notes-field', '');
      await _submit(tester);

      final b = _submitted.single;
      expect(b.waterTempC, isNull);
      expect(b.grindSetting, isNull);
      expect(b.espresso!.shotTimeS, isNull);
      expect(b.notes, isNull);
    });

    testWidgets('tapping the chosen taste clears it', (tester) async {
      await _pump(tester, initial: _stored);

      await tester.tap(find.text('Balanced'));
      await _submit(tester);

      expect(_submitted.single.taste, isNull);
    });

    testWidgets('Clear removes the rating', (tester) async {
      await _pump(tester, initial: _stored);

      await tester.tap(find.text('Clear'));
      await _submit(tester);

      expect(_submitted.single.rating, isNull);
    });

    testWidgets('still requires dose and yield', (tester) async {
      await _pump(tester, initial: _stored);

      await _type(tester, 'dose-field', '');
      await _submit(tester);

      expect(find.text('Required'), findsOneWidget);
      expect(_submitted, isEmpty);
    });

    testWidgets('keeps the values after saving changes', (tester) async {
      await _pump(tester, initial: _stored);

      await _submit(tester);

      expect(_text(tester, 'yield-field'), '37.25');
    });
  });

  group('when saving fails', () {
    testWidgets('shows an error, keeps the entries and allows another try', (
      tester,
    ) async {
      await _pump(
        tester,
        initial: _stored,
        onSubmit: (_) => Future.error(StateError('nope')),
      );

      await _type(tester, 'dose-field', '19');
      await _submit(tester);

      expect(find.text('Could not save the brew. Try again.'), findsOneWidget);
      expect(_text(tester, 'dose-field'), '19');
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('save-button')))
            .onPressed,
        isNotNull,
      );
    });
  });

  group('bean', () {
    const guji = Bean(id: 'guji', name: 'Guji Natural');
    const kenya = Bean(id: 'kenya', name: 'Kenya AA');

    Brew shot(String id, {String? bean, DateTime? at}) => Brew(
      id: id,
      brewedAt: at ?? DateTime(2026, 11, 30, 8),
      doseG: 18,
      details: EspressoDetails(yieldG: 36),
      beanId: bean,
    );

    String? shown(WidgetTester tester) => tester
        .widget<DropdownButton<String?>>(find.byKey(const Key('bean-field')))
        .value;

    Future<void> pick(WidgetTester tester, String name) async {
      await tester.tap(find.byKey(const Key('bean-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    Future<void> fillRequired(WidgetTester tester) async {
      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
    }

    group('with no beans in the library', () {
      testWidgets('explains where to add one, and shows no dropdown', (
        tester,
      ) async {
        await _pump(tester);
        await tester.pump();

        expect(find.byKey(const Key('no-beans-note')), findsOneWidget);
        expect(
          find.text('No beans yet. Add one in the Pantry tab.'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('bean-field')), findsNothing);
      });

      testWidgets('a shot can still be saved, with no bean', (tester) async {
        await _pump(tester);
        await tester.pump();

        await fillRequired(tester);
        await _submit(tester);

        expect(_submitted.single.beanId, isNull);
      });

      testWidgets('the dropdown appears once a bean is added', (tester) async {
        final beans = FakeBeanRepository();
        await _pump(tester, beans: beans);
        await tester.pump();
        expect(find.byKey(const Key('bean-field')), findsNothing);

        await beans.add(
          guji,
          Bag(id: 'bag-guji', beanId: 'guji', addedAt: DateTime(2026, 11, 1)),
        );
        await tester.pump();
        await tester.pump();

        expect(find.byKey(const Key('bean-field')), findsOneWidget);
        expect(find.byKey(const Key('no-beans-note')), findsNothing);
      });
    });

    group('logging a new shot', () {
      testWidgets('starts on None when no bean has been used yet', (
        tester,
      ) async {
        await _pump(tester, beans: FakeBeanRepository([guji, kenya]));
        await tester.pump();

        expect(shown(tester), isNull);
        expect(find.text('None'), findsOneWidget);
      });

      testWidgets('lists None and every bean', (tester) async {
        await _pump(tester, beans: FakeBeanRepository([guji, kenya]));
        await tester.pump();

        await tester.tap(find.byKey(const Key('bean-field')));
        await tester.pumpAndSettle();

        expect(find.text('None'), findsWidgets);
        expect(find.text('Guji Natural'), findsOneWidget);
        expect(find.text('Kenya AA'), findsOneWidget);
      });

      testWidgets('saves the chosen bean', (tester) async {
        await _pump(tester, beans: FakeBeanRepository([guji, kenya]));
        await tester.pump();

        await fillRequired(tester);
        await pick(tester, 'Kenya AA');
        await _submit(tester);

        expect(_submitted.single.beanId, 'kenya');
      });

      testWidgets('can be put back to None', (tester) async {
        await _pump(tester, beans: FakeBeanRepository([guji, kenya]));
        await tester.pump();

        await fillRequired(tester);
        await pick(tester, 'Guji Natural');
        await pick(tester, 'None');
        await _submit(tester);

        expect(_submitted.single.beanId, isNull);
      });

      testWidgets('pre-selects the bean from the most recent shot', (
        tester,
      ) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji, kenya]),
          brews: FakeBrewRepository([
            shot('old', bean: 'guji', at: DateTime(2026, 11, 28, 8)),
            shot('new', bean: 'kenya', at: DateTime(2026, 11, 30, 8)),
          ]),
        );
        await tester.pump();
        await tester.pump();

        expect(shown(tester), 'kenya');
      });

      testWidgets('saves the pre-selected bean if you leave it alone', (
        tester,
      ) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji, kenya]),
          brews: FakeBrewRepository([shot('1', bean: 'guji')]),
        );
        await tester.pump();
        await tester.pump();

        await fillRequired(tester);
        await _submit(tester);

        expect(_submitted.single.beanId, 'guji');
      });

      testWidgets('you can switch away from the pre-selected bean', (
        tester,
      ) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji, kenya]),
          brews: FakeBrewRepository([shot('1', bean: 'guji')]),
        );
        await tester.pump();
        await tester.pump();

        await fillRequired(tester);
        await pick(tester, 'Kenya AA');
        await _submit(tester);

        expect(_submitted.single.beanId, 'kenya');
      });

      testWidgets('you can switch the pre-selected bean to None', (
        tester,
      ) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji]),
          brews: FakeBrewRepository([shot('1', bean: 'guji')]),
        );
        await tester.pump();
        await tester.pump();

        await fillRequired(tester);
        await pick(tester, 'None');
        await _submit(tester);

        expect(_submitted.single.beanId, isNull);
      });

      testWidgets('does not pre-select a bean that has been deleted', (
        tester,
      ) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji]),
          brews: FakeBrewRepository([shot('1', bean: 'gone')]),
        );
        await tester.pump();
        await tester.pump();

        expect(shown(tester), isNull);
        await fillRequired(tester);
        await _submit(tester);
        expect(_submitted.single.beanId, isNull);
      });

      testWidgets('shots without a bean do not change the pre-selection', (
        tester,
      ) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji]),
          brews: FakeBrewRepository([
            shot('with', bean: 'guji', at: DateTime(2026, 11, 28, 8)),
            shot('without', at: DateTime(2026, 11, 30, 8)),
          ]),
        );
        await tester.pump();
        await tester.pump();

        expect(shown(tester), 'guji');
      });

      testWidgets('after saving and clearing, goes back to the pre-selection', (
        tester,
      ) async {
        await _pump(
          tester,
          resetAfterSubmit: true,
          beans: FakeBeanRepository([guji, kenya]),
          brews: FakeBrewRepository([shot('1', bean: 'kenya')]),
        );
        await tester.pump();
        await tester.pump();

        await fillRequired(tester);
        await pick(tester, 'None');
        expect(shown(tester), isNull);
        await _submit(tester);

        expect(shown(tester), 'kenya');
      });
    });

    group('editing a shot', () {
      testWidgets("shows the shot's own bean, not the last one used", (
        tester,
      ) async {
        await _pump(
          tester,
          initial: shot('s', bean: 'guji'),
          beans: FakeBeanRepository([guji, kenya]),
          brews: FakeBrewRepository([shot('other', bean: 'kenya')]),
        );
        await tester.pump();
        await tester.pump();

        expect(shown(tester), 'guji');
      });

      testWidgets('a shot with no bean stays on None', (tester) async {
        await _pump(
          tester,
          initial: shot('s'),
          beans: FakeBeanRepository([guji, kenya]),
          brews: FakeBrewRepository([shot('other', bean: 'kenya')]),
        );
        await tester.pump();
        await tester.pump();

        expect(shown(tester), isNull);
        await _submit(tester);
        expect(_submitted.single.beanId, isNull);
      });

      testWidgets('saving without touching it keeps the bean', (tester) async {
        await _pump(
          tester,
          initial: shot('s', bean: 'guji'),
          beans: FakeBeanRepository([guji, kenya]),
        );
        await tester.pump();

        await _submit(tester);

        expect(_submitted.single.beanId, 'guji');
      });

      testWidgets('can change to another bean', (tester) async {
        await _pump(
          tester,
          initial: shot('s', bean: 'guji'),
          beans: FakeBeanRepository([guji, kenya]),
        );
        await tester.pump();

        await pick(tester, 'Kenya AA');
        await _submit(tester);

        expect(_submitted.single.beanId, 'kenya');
      });

      testWidgets('can remove the bean', (tester) async {
        await _pump(
          tester,
          initial: shot('s', bean: 'guji'),
          beans: FakeBeanRepository([guji, kenya]),
        );
        await tester.pump();

        await pick(tester, 'None');
        await _submit(tester);

        expect(_submitted.single.beanId, isNull);
      });

      testWidgets(
        'a deleted bean reads as None but the link is kept if untouched',
        (tester) async {
          await _pump(
            tester,
            initial: shot('s', bean: 'gone'),
            beans: FakeBeanRepository([guji]),
          );
          await tester.pump();

          expect(shown(tester), isNull);
          await _type(tester, 'dose-field', '19');
          await _submit(tester);

          expect(_submitted.single.beanId, 'gone');
        },
      );

      testWidgets('a deleted bean can be replaced by a real one', (
        tester,
      ) async {
        await _pump(
          tester,
          initial: shot('s', bean: 'gone'),
          beans: FakeBeanRepository([guji]),
        );
        await tester.pump();

        await pick(tester, 'Guji Natural');
        await _submit(tester);

        expect(_submitted.single.beanId, 'guji');
      });
    });
  });

  group('splitting the dose across bags', () {
    const guji = Bean(id: 'guji', name: 'Guji Natural');
    const kenya = Bean(id: 'kenya', name: 'Kenya AA');

    Bag bag(String id, String bean, DateTime roast, {double? size = 250}) =>
        Bag(
          id: id,
          beanId: bean,
          addedAt: DateTime(2026, 11, 1),
          roastDate: roast,
          sizeG: size,
        );

    final oldGuji = bag('guji-old', 'guji', DateTime(2026, 10, 3));
    final newGuji = bag('guji-new', 'guji', DateTime(2026, 11, 21), size: 340);
    final kenyaBag = bag('kenya-1', 'kenya', DateTime(2026, 11, 10));

    Brew shot(
      String id, {
      String? bean,
      List<BagShare> shares = const [],
      double dose = 18,
    }) => Brew(
      id: id,
      brewedAt: DateTime(2026, 11, 30, 8),
      doseG: dose,
      details: EspressoDetails(yieldG: 36),
      beanId: bean,
      bagShares: shares,
    );

    Future<void> pick(WidgetTester tester, String name) async {
      await tester.tap(find.byKey(const Key('bean-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    Future<void> fill(WidgetTester tester, {String dose = '18'}) async {
      await _type(tester, 'dose-field', dose);
      await _type(tester, 'yield-field', '36');
    }

    group('logging a new shot', () {
      testWidgets("takes the whole dose from the bean's only bag", (
        tester,
      ) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji, kenya], [oldGuji, kenyaBag]),
        );
        await tester.pump();

        await fill(tester);
        await pick(tester, 'Kenya AA');
        await _submit(tester);

        expect(_submitted.single.beanId, 'kenya');
        expect(_submitted.single.bagShares, const [
          BagShare(bagId: 'kenya-1', grams: 18),
        ]);
      });

      testWidgets('uses the oldest bag, whatever order they were added in', (
        tester,
      ) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji], [newGuji, oldGuji]),
        );
        await tester.pump();

        await fill(tester);
        await pick(tester, 'Guji Natural');
        await _submit(tester);

        expect(_submitted.single.bagShares, const [
          BagShare(bagId: 'guji-old', grams: 18),
        ]);
      });

      testWidgets(
        'a dose bigger than the oldest bag carries on into the next one',
        (tester) async {
          // 10 g left in the old bag, a 250 g bag behind it, an 18 g shot.
          final small = bag(
            'guji-old',
            'guji',
            DateTime(2026, 10, 3),
            size: 10,
          );
          final big = bag('guji-new', 'guji', DateTime(2026, 11, 21));
          await _pump(tester, beans: FakeBeanRepository([guji], [small, big]));
          await tester.pump();

          await fill(tester);
          await pick(tester, 'Guji Natural');
          await _submit(tester);

          expect(_submitted.single.bagShares, const [
            BagShare(bagId: 'guji-old', grams: 10),
            BagShare(bagId: 'guji-new', grams: 8),
          ]);
        },
      );

      testWidgets(
        'counts what earlier shots already took from the oldest bag',
        (tester) async {
          await _pump(
            tester,
            beans: FakeBeanRepository([guji], [oldGuji, newGuji]),
            brews: FakeBrewRepository([
              shot(
                '1',
                bean: 'guji',
                shares: const [BagShare(bagId: 'guji-old', grams: 240)],
              ),
            ]),
          );
          await tester.pump();
          await tester.pump();

          await fill(tester);
          await _submit(tester); // guji is pre-selected from the last shot

          expect(_submitted.single.bagShares, const [
            BagShare(bagId: 'guji-old', grams: 10),
            BagShare(bagId: 'guji-new', grams: 8),
          ]);
        },
      );

      testWidgets('skips a bag that is already used up', (tester) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji], [oldGuji, newGuji]),
          brews: FakeBrewRepository([
            shot(
              '1',
              bean: 'guji',
              shares: const [BagShare(bagId: 'guji-old', grams: 250)],
            ),
          ]),
        );
        await tester.pump();
        await tester.pump();

        await fill(tester);
        await _submit(tester);

        expect(_submitted.single.bagShares, const [
          BagShare(bagId: 'guji-new', grams: 18),
        ]);
      });

      testWidgets('counts nothing against any bag once every bag is used up', (
        tester,
      ) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji], [oldGuji, newGuji]),
          brews: FakeBrewRepository([
            shot(
              '1',
              bean: 'guji',
              shares: const [
                BagShare(bagId: 'guji-old', grams: 250),
                BagShare(bagId: 'guji-new', grams: 340),
              ],
            ),
          ]),
        );
        await tester.pump();
        await tester.pump();

        await fill(tester);
        await _submit(tester);

        expect(
          _submitted.single.beanId,
          'guji',
          reason: 'the shot still saves',
        );
        expect(_submitted.single.bagShares, isEmpty);
      });

      testWidgets('has no shares when the bean has no bags', (tester) async {
        await _pump(tester, beans: FakeBeanRepository([guji]));
        await tester.pump();

        await fill(tester);
        await pick(tester, 'Guji Natural');
        await _submit(tester);

        expect(_submitted.single.beanId, 'guji');
        expect(_submitted.single.bagShares, isEmpty);
      });

      testWidgets('has no shares when there is no bean', (tester) async {
        await _pump(tester, beans: FakeBeanRepository([guji], [oldGuji]));
        await tester.pump();

        await fill(tester);
        await _submit(tester);

        expect(_submitted.single.beanId, isNull);
        expect(_submitted.single.bagShares, isEmpty);
      });

      testWidgets('switching to None drops the shares too', (tester) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji], [oldGuji]),
          brews: FakeBrewRepository([
            shot(
              '1',
              bean: 'guji',
              shares: const [BagShare(bagId: 'guji-old', grams: 18)],
            ),
          ]),
        );
        await tester.pump();
        await tester.pump();

        await fill(tester);
        await pick(tester, 'None');
        await _submit(tester);

        expect(_submitted.single.bagShares, isEmpty);
      });

      testWidgets("another bean's bags are never used", (tester) async {
        await _pump(
          tester,
          beans: FakeBeanRepository([guji, kenya], [oldGuji, kenyaBag]),
        );
        await tester.pump();

        await fill(tester);
        await pick(tester, 'Guji Natural');
        await _submit(tester);

        expect(_submitted.single.bagShares.map((s) => s.bagId), ['guji-old']);
      });

      testWidgets('a bag of unknown size takes what the sized one could not', (
        tester,
      ) async {
        final small = bag('small', 'guji', DateTime(2026, 10, 3), size: 10);
        final unsized = bag(
          'unsized',
          'guji',
          DateTime(2026, 11, 1),
          size: null,
        );
        await _pump(
          tester,
          beans: FakeBeanRepository([guji], [small, unsized]),
        );
        await tester.pump();

        await fill(tester);
        await pick(tester, 'Guji Natural');
        await _submit(tester);

        expect(_submitted.single.bagShares, const [
          BagShare(bagId: 'small', grams: 10),
          BagShare(bagId: 'unsized', grams: 8),
        ]);
      });

      testWidgets('the shares always add up to the dose', (tester) async {
        final small = bag('small', 'guji', DateTime(2026, 10, 3), size: 10);
        await _pump(
          tester,
          beans: FakeBeanRepository([guji], [small, newGuji]),
        );
        await tester.pump();

        await fill(tester, dose: '18.5');
        await pick(tester, 'Guji Natural');
        await _submit(tester);

        final total = _submitted.single.bagShares.fold<double>(
          0,
          (s, x) => s + x.grams,
        );
        expect(total, 18.5);
      });
    });

    group('editing a shot', () {
      final split = shot(
        's',
        bean: 'guji',
        shares: const [
          BagShare(bagId: 'guji-old', grams: 10),
          BagShare(bagId: 'guji-new', grams: 8),
        ],
      );
      final smallOld = bag('guji-old', 'guji', DateTime(2026, 10, 3), size: 10);

      testWidgets(
        'saving without changing the bean or dose keeps the split as it was',
        (tester) async {
          await _pump(
            tester,
            initial: split,
            beans: FakeBeanRepository([guji], [smallOld, newGuji]),
            brews: FakeBrewRepository([split]),
          );
          await tester.pump();
          await tester.pump();

          await _type(tester, 'notes-field', 'Sweet');
          await _submit(tester);

          expect(_submitted.single.bagShares, split.bagShares);
        },
      );

      testWidgets('picking the same bean again keeps the split', (
        tester,
      ) async {
        await _pump(
          tester,
          initial: split,
          beans: FakeBeanRepository([guji], [smallOld, newGuji]),
          brews: FakeBrewRepository([split]),
        );
        await tester.pump();
        await tester.pump();

        await pick(tester, 'Guji Natural');
        await _submit(tester);

        expect(_submitted.single.bagShares, split.bagShares);
      });

      testWidgets(
        'a bigger dose works the split out again, not counting its own old grams',
        (tester) async {
          await _pump(
            tester,
            initial: split,
            beans: FakeBeanRepository([guji], [smallOld, newGuji]),
            brews: FakeBrewRepository([split]),
          );
          await tester.pump();
          await tester.pump();

          await _type(tester, 'dose-field', '20');
          await _submit(tester);

          // Its own 10 g and 8 g are taken back out first: the old bag is
          // empty again, so it gives its 10 g, and the next bag the other 10 g.
          expect(_submitted.single.bagShares, const [
            BagShare(bagId: 'guji-old', grams: 10),
            BagShare(bagId: 'guji-new', grams: 10),
          ]);
        },
      );

      testWidgets('a smaller dose comes back out of the oldest bag only', (
        tester,
      ) async {
        await _pump(
          tester,
          initial: split,
          beans: FakeBeanRepository([guji], [smallOld, newGuji]),
          brews: FakeBrewRepository([split]),
        );
        await tester.pump();
        await tester.pump();

        await _type(tester, 'dose-field', '6');
        await _submit(tester);

        expect(_submitted.single.bagShares, const [
          BagShare(bagId: 'guji-old', grams: 6),
        ]);
      });

      testWidgets(
        "other shots' grams still count when it is worked out again",
        (tester) async {
          final other = shot(
            'other',
            bean: 'guji',
            shares: const [BagShare(bagId: 'guji-old', grams: 4)],
          );
          final mine = shot(
            's',
            bean: 'guji',
            shares: const [BagShare(bagId: 'guji-old', grams: 6)],
          );
          await _pump(
            tester,
            initial: mine,
            beans: FakeBeanRepository([guji], [smallOld, newGuji]),
            brews: FakeBrewRepository([mine, other]),
          );
          await tester.pump();
          await tester.pump();

          await _type(tester, 'dose-field', '10');
          await _submit(tester);

          // The other shot took 4 g, so only 6 g of the old bag is left.
          expect(_submitted.single.bagShares, const [
            BagShare(bagId: 'guji-old', grams: 6),
            BagShare(bagId: 'guji-new', grams: 4),
          ]);
        },
      );

      testWidgets("changing to another bean uses that bean's bags", (
        tester,
      ) async {
        await _pump(
          tester,
          initial: split,
          beans: FakeBeanRepository(
            [guji, kenya],
            [smallOld, newGuji, kenyaBag],
          ),
          brews: FakeBrewRepository([split]),
        );
        await tester.pump();
        await tester.pump();

        await pick(tester, 'Kenya AA');
        await _submit(tester);

        expect(_submitted.single.beanId, 'kenya');
        expect(_submitted.single.bagShares, const [
          BagShare(bagId: 'kenya-1', grams: 18),
        ]);
      });

      testWidgets('removing the bean drops the shares', (tester) async {
        await _pump(
          tester,
          initial: split,
          beans: FakeBeanRepository([guji], [smallOld, newGuji]),
          brews: FakeBrewRepository([split]),
        );
        await tester.pump();
        await tester.pump();

        await pick(tester, 'None');
        await _submit(tester);

        expect(_submitted.single.bagShares, isEmpty);
      });

      testWidgets('adding a bean to a shot that had none works the split out', (
        tester,
      ) async {
        await _pump(
          tester,
          initial: shot('s'),
          beans: FakeBeanRepository([guji], [smallOld, newGuji]),
        );
        await tester.pump();

        await pick(tester, 'Guji Natural');
        await _submit(tester);

        expect(_submitted.single.bagShares, const [
          BagShare(bagId: 'guji-old', grams: 10),
          BagShare(bagId: 'guji-new', grams: 8),
        ]);
      });

      testWidgets(
        'a shot with a bean but no shares stays that way if left alone',
        (tester) async {
          await _pump(
            tester,
            initial: shot('s', bean: 'guji'),
            beans: FakeBeanRepository([guji], [smallOld]),
          );
          await tester.pump();

          await _type(tester, 'notes-field', 'Sweet');
          await _submit(tester);

          expect(_submitted.single.bagShares, isEmpty);
        },
      );

      testWidgets(
        'a shot whose bean was deleted keeps its shares if untouched',
        (tester) async {
          final orphan = shot(
            's',
            bean: 'gone',
            shares: const [BagShare(bagId: 'gone-bag', grams: 18)],
          );
          await _pump(
            tester,
            initial: orphan,
            beans: FakeBeanRepository([guji], [smallOld]),
          );
          await tester.pump();

          await _type(tester, 'notes-field', 'Sweet');
          await _submit(tester);

          expect(_submitted.single.beanId, 'gone');
          expect(_submitted.single.bagShares, orphan.bagShares);
        },
      );
    });
  });
}
