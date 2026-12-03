import 'package:brewshare/features/teas/data/tea_providers.dart';

import '../../../helpers/fake_tea_repository.dart';

import 'package:brewshare/features/brews/domain/brew_method.dart';

import '../../../helpers/fake_bean_repository.dart';

import 'package:brewshare/features/beans/data/bean_providers.dart';

import 'dart:async';

import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/log/ui/log_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_brew_repository.dart';

final _now = DateTime(2026, 12, 1, 9, 30);

class _ThrowingRepository extends FakeBrewRepository {
  @override
  Future<void> add(Brew brew) => Future.error(StateError('disk full'));
}

class _SlowRepository extends FakeBrewRepository {
  final completer = Completer<void>();
  int addCalls = 0;

  @override
  Future<void> add(Brew brew) async {
    addCalls++;
    await completer.future;
    await super.add(brew);
  }
}

Future<void> _pump(
  WidgetTester tester,
  FakeBrewRepository repo, {
  VoidCallback? onSaved,
  FakeBeanRepository? beans,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  var next = 0;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        brewRepositoryProvider.overrideWithValue(repo),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        beanRepositoryProvider.overrideWithValue(beans ?? FakeBeanRepository()),
        nowProvider.overrideWithValue(() => _now),
        idGeneratorProvider.overrideWithValue(() => 'id-${++next}'),
      ],
      child: MaterialApp(home: LogScreen(onSaved: onSaved)),
    ),
  );
}

Future<void> _type(WidgetTester tester, String key, String text) =>
    tester.enterText(find.byKey(Key(key)), text);

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
  // Saving waits for the shots and bags to load, which takes a frame or two.
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

List<Brew> _saved(FakeBrewRepository repo) => repo.brews;

String _ratio(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('ratio-text'))).data!;

bool _chipSelected(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  group('layout', () {
    testWidgets('shows every field, the taste chips, rating, notes and Save', (
      tester,
    ) async {
      await _pump(tester, FakeBrewRepository());

      expect(find.text('Log a brew'), findsOneWidget);
      for (final key in [
        'dose-field',
        'yield-field',
        'temp-field',
        'grind-field',
        'time-field',
        'notes-field',
        'save-button',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      // The coffee tastes only: tea's are offered for tea brews.
      for (final taste in Taste.forDrink(DrinkKind.coffee)) {
        expect(find.widgetWithText(ChoiceChip, taste.label), findsOneWidget);
      }
      expect(find.widgetWithText(ChoiceChip, 'Astringent'), findsNothing);
      expect(find.text('Not rated'), findsOneWidget);
      expect(find.text('Save brew'), findsOneWidget);
    });

    testWidgets('starts with no errors showing', (tester) async {
      await _pump(tester, FakeBrewRepository());

      expect(find.text('Required'), findsNothing);
    });
  });

  group('methods', () {
    testWidgets('the shot timer is for espresso: hidden for pour-over', (
      tester,
    ) async {
      await _pump(tester, FakeBrewRepository());
      await tester.pump();
      expect(find.byKey(const Key('shot-timer')), findsOneWidget);

      await tester.tap(find.byKey(const Key('method-pourOver')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shot-timer')), findsNothing);

      await tester.tap(find.byKey(const Key('method-espresso')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('shot-timer')), findsOneWidget);
    });

    testWidgets('a pour-over is saved, confirmed and the form stays on it', (
      tester,
    ) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);
      await tester.pump();

      await tester.tap(find.byKey(const Key('method-pourOver')));
      await tester.pumpAndSettle();
      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '250');
      await _save(tester);

      expect(_saved(repo).single.details, const PourOverDetails(waterG: 250));
      expect(find.text('Brew saved'), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('method-pourOver')))
            .selected,
        isTrue,
      );
      expect(find.byKey(const Key('shot-timer')), findsNothing);
    });
  });

  group('after saving', () {
    double offset(WidgetTester tester) =>
        tester.widget<ListView>(find.byType(ListView)).controller!.offset;

    testWidgets('the form is back at the top for the next brew', (
      tester,
    ) async {
      await _pump(tester, FakeBrewRepository());
      // A phone-sized screen, so the form has to scroll to reach Save.
      tester.view.physicalSize = const Size(1000, 700);
      await tester.pump();

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await tester.scrollUntilVisible(
        find.byKey(const Key('save-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(offset(tester), greaterThan(0), reason: 'scrolled down to Save');

      await _save(tester);

      expect(offset(tester), 0);
      expect(
        tester.getTopLeft(find.byKey(const Key('method-selector'))).dy,
        greaterThanOrEqualTo(0),
        reason: 'the method chips are on screen',
      );
    });

    testWidgets('a failed save keeps your place', (tester) async {
      await _pump(tester, _ThrowingRepository());
      tester.view.physicalSize = const Size(1000, 700);
      await tester.pump();

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await tester.scrollUntilVisible(
        find.byKey(const Key('save-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final before = offset(tester);

      await _save(tester);

      expect(offset(tester), before);
    });
  });

  group('ratio preview', () {
    testWidgets('is blank until dose and yield are filled', (tester) async {
      await _pump(tester, FakeBrewRepository());
      expect(_ratio(tester), '');

      await _type(tester, 'dose-field', '18');
      await tester.pump();
      expect(_ratio(tester), '');
    });

    testWidgets('updates as you type', (tester) async {
      await _pump(tester, FakeBrewRepository());

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await tester.pump();
      expect(_ratio(tester), '1:2.0');

      await _type(tester, 'yield-field', '45');
      await tester.pump();
      expect(_ratio(tester), '1:2.5');
    });

    testWidgets(
      'label sits inside when blank and floats once there is a ratio',
      (tester) async {
        await _pump(tester, FakeBrewRepository());
        bool isEmpty() => tester
            .widget<InputDecorator>(
              find.ancestor(
                of: find.byKey(const Key('ratio-text')),
                matching: find.byType(InputDecorator),
              ),
            )
            .isEmpty;

        expect(isEmpty(), isTrue);

        await _type(tester, 'dose-field', '18');
        await _type(tester, 'yield-field', '36');
        await tester.pump();
        expect(isEmpty(), isFalse);

        await _type(tester, 'dose-field', '');
        await tester.pump();
        expect(isEmpty(), isTrue);
      },
    );

    testWidgets('understands comma decimals', (tester) async {
      await _pump(tester, FakeBrewRepository());

      await _type(tester, 'dose-field', '18,5');
      await _type(tester, 'yield-field', '37');
      await tester.pump();

      expect(_ratio(tester), '1:2.0');
    });

    testWidgets('is blank when dose is zero', (tester) async {
      await _pump(tester, FakeBrewRepository());

      await _type(tester, 'dose-field', '0');
      await _type(tester, 'yield-field', '36');
      await tester.pump();

      expect(_ratio(tester), '');
    });
  });

  group('validation', () {
    testWidgets(
      'empty form shows Required for dose and yield and saves nothing',
      (tester) async {
        final repo = FakeBrewRepository();
        var saved = 0;
        await _pump(tester, repo, onSaved: () => saved++);

        await _save(tester);

        expect(find.text('Required'), findsNWidgets(2));
        expect(_saved(repo), isEmpty);
        expect(saved, 0);
      },
    );

    testWidgets('out-of-range dose and yield show hints', (tester) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);

      await _type(tester, 'dose-field', '500');
      await _type(tester, 'yield-field', '0');
      await _save(tester);

      expect(find.text('Use 1-100 g'), findsOneWidget);
      expect(find.text('Use 1-300 g'), findsOneWidget);
      expect(_saved(repo), isEmpty);
    });

    testWidgets('a bad optional temperature blocks saving', (tester) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _type(tester, 'temp-field', '20');
      await _save(tester);

      expect(find.text('Use 50-100'), findsOneWidget);
      expect(_saved(repo), isEmpty);
    });

    testWidgets('a bad optional time blocks saving', (tester) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _type(tester, 'time-field', '999');
      await _save(tester);

      expect(find.text('Use 1-300 s'), findsOneWidget);
      expect(_saved(repo), isEmpty);
    });

    testWidgets('number fields refuse letters', (tester) async {
      await _pump(tester, FakeBrewRepository());

      await _type(tester, 'dose-field', '1a8');
      await _type(tester, 'time-field', '2x8');

      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('dose-field')))
            .controller!
            .text,
        '18',
      );
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('time-field')))
            .controller!
            .text,
        '28',
      );
    });
  });

  group('saving', () {
    testWidgets('saves a minimal brew with only dose and yield', (
      tester,
    ) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _save(tester);

      expect(_saved(repo), [
        Brew(
          id: 'id-1',
          brewedAt: _now,
          doseG: 18,
          details: EspressoDetails(yieldG: 36),
        ),
      ]);
    });

    testWidgets('saves every field', (tester) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);

      await _type(tester, 'dose-field', '18.5');
      await _type(tester, 'yield-field', '37');
      await _type(tester, 'temp-field', '93.5');
      await _type(tester, 'grind-field', '14');
      await _type(tester, 'time-field', '28');
      await _type(tester, 'notes-field', 'Sweet, caramel');
      await tester.tap(find.text('Balanced'));
      await tester.tap(find.byType(Slider));
      await tester.pump();
      await _save(tester);

      expect(_saved(repo), [
        Brew(
          id: 'id-1',
          brewedAt: _now,
          doseG: 18.5,
          details: EspressoDetails(yieldG: 37, shotTimeS: 28),
          waterTempC: 93.5,
          grindSetting: '14',
          notes: 'Sweet, caramel',
          taste: Taste.balanced,
          rating: 5.5,
        ),
      ]);
    });

    testWidgets('saves comma decimals as numbers', (tester) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);

      await _type(tester, 'dose-field', '18,5');
      await _type(tester, 'yield-field', '37,25');
      await _save(tester);

      final brew = (_saved(repo)).single;
      expect(brew.doseG, 18.5);
      expect(brew.espresso!.yieldG, 37.25);
    });

    testWidgets('trims grind and notes, and blank text is saved as nothing', (
      tester,
    ) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _type(tester, 'grind-field', '  14  ');
      await _type(tester, 'notes-field', '   ');
      await _save(tester);

      final brew = (_saved(repo)).single;
      expect(brew.grindSetting, '14');
      expect(brew.notes, isNull);
    });

    testWidgets('each save gets a new id', (tester) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);

      for (var i = 0; i < 2; i++) {
        await _type(tester, 'dose-field', '18');
        await _type(tester, 'yield-field', '36');
        await _save(tester);
      }

      final ids = (_saved(repo)).map((b) => b.id).toSet();
      expect(ids, {'id-1', 'id-2'});
    });

    testWidgets('clears the form, confirms, and calls onSaved', (tester) async {
      final repo = FakeBrewRepository();
      var saved = 0;
      await _pump(tester, repo, onSaved: () => saved++);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _type(tester, 'notes-field', 'Nice');
      await tester.tap(find.text('Sour'));
      await tester.tap(find.byType(Slider));
      await tester.pump();
      await _save(tester);

      for (final key in ['dose-field', 'yield-field', 'notes-field']) {
        expect(
          tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text,
          isEmpty,
          reason: key,
        );
      }
      expect(_chipSelected(tester, 'Sour'), isFalse);
      expect(find.text('Not rated'), findsOneWidget);
      expect(_ratio(tester), '');
      expect(find.text('Required'), findsNothing);
      expect(find.text('Brew saved'), findsOneWidget);
      expect(saved, 1);
    });

    testWidgets('keeps your entries and shows an error if saving fails', (
      tester,
    ) async {
      var saved = 0;
      await _pump(tester, _ThrowingRepository(), onSaved: () => saved++);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _save(tester);

      expect(find.text('Could not save the brew. Try again.'), findsOneWidget);
      expect(find.text('Brew saved'), findsNothing);
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('dose-field')))
            .controller!
            .text,
        '18',
      );
      expect(saved, 0);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('save-button')))
            .onPressed,
        isNotNull,
        reason: 'can try again',
      );
    });

    testWidgets('a second tap while saving does not save twice', (
      tester,
    ) async {
      final repo = _SlowRepository();
      await _pump(tester, repo);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pump();

      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('save-button')))
            .onPressed,
        isNull,
      );
      await tester.tap(
        find.byKey(const Key('save-button')),
        warnIfMissed: false,
      );
      repo.completer.complete();
      await tester.pumpAndSettle();

      expect(repo.addCalls, 1);
      expect(_saved(repo), hasLength(1));
    });
  });

  group('taste and rating', () {
    testWidgets('picking a taste selects it, tapping again clears it', (
      tester,
    ) async {
      await _pump(tester, FakeBrewRepository());

      await tester.tap(find.text('Sour'));
      await tester.pump();
      expect(_chipSelected(tester, 'Sour'), isTrue);

      await tester.tap(find.text('Bitter'));
      await tester.pump();
      expect(_chipSelected(tester, 'Sour'), isFalse);
      expect(_chipSelected(tester, 'Bitter'), isTrue);

      await tester.tap(find.text('Bitter'));
      await tester.pump();
      expect(_chipSelected(tester, 'Bitter'), isFalse);
    });

    testWidgets('moving the slider sets a rating and Clear removes it', (
      tester,
    ) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo);

      await tester.tap(find.byType(Slider));
      await tester.pump();
      expect(find.text('5.5 / 10'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(find.text('Not rated'), findsOneWidget);

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _save(tester);
      expect((_saved(repo)).single.rating, isNull);
    });
  });

  group('bean', () {
    const guji = Bean(id: 'guji', name: 'Guji Natural');
    final gujiBag = Bag(
      id: 'guji-bag',
      beanId: 'guji',
      addedAt: DateTime(2026, 11, 1),
      sizeG: 250,
    );

    String? shown(WidgetTester tester) => tester
        .widget<DropdownButton<String?>>(find.byKey(const Key('bean-field')))
        .value;

    testWidgets('a shot logged with a bean is saved with it', (tester) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo, beans: FakeBeanRepository([guji], [gujiBag]));
      await tester.pump();

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await tester.tap(find.byKey(const Key('bean-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guji Natural').last);
      await tester.pumpAndSettle();
      await _save(tester);

      expect(_saved(repo).single.beanId, 'guji');
    });

    testWidgets('a shot logged without a bean is saved without one', (
      tester,
    ) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo, beans: FakeBeanRepository([guji], [gujiBag]));
      await tester.pump();

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _save(tester);

      expect(_saved(repo).single.beanId, isNull);
    });

    testWidgets('after logging, the form is ready on the same bean', (
      tester,
    ) async {
      final repo = FakeBrewRepository();
      await _pump(tester, repo, beans: FakeBeanRepository([guji], [gujiBag]));
      await tester.pump();
      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await tester.tap(find.byKey(const Key('bean-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guji Natural').last);
      await tester.pumpAndSettle();
      await _save(tester);
      await tester.pump();

      expect(shown(tester), 'guji');
    });

    testWidgets('with no beans it says where to add one', (tester) async {
      await _pump(tester, FakeBrewRepository());
      await tester.pump();

      expect(
        find.text('No beans yet. Add one in the Pantry tab.'),
        findsOneWidget,
      );
    });
  });
}
