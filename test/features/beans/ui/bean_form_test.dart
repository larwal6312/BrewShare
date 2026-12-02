import 'dart:async';

import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/ui/bean_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 1, 9, 30);

late List<Bean> _beans;
late List<Bag> _bags;

Future<void> _pump(
  WidgetTester tester, {
  Bean? initial,
  Future<void> Function(Bean, Bag?)? onSubmit,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  _beans = [];
  _bags = [];
  var next = 0;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        nowProvider.overrideWithValue(() => _now),
        // The bean takes the first id, its bag the second.
        idGeneratorProvider.overrideWithValue(() => 'id-${++next}'),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: BeanForm(
            initial: initial,
            // A new bean also asks for its first bag; editing covers the
            // coffee only.
            includeBag: initial == null,
            submitLabel: initial == null ? 'Save bean' : 'Save changes',
            onSubmit:
                onSubmit ??
                (bean, bag) async {
                  _beans.add(bean);
                  if (bag != null) _bags.add(bag);
                },
          ),
        ),
      ),
    ),
  );
}

Future<void> _type(WidgetTester tester, String key, String text) =>
    tester.enterText(find.byKey(Key(key)), text);

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
}

String _dateText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('roast-date-text'))).data!;

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

bool _chipSelected(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

Future<void> _openDatePicker(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('roast-date-field')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows every field and the button label', (tester) async {
    await _pump(tester);

    for (final key in [
      'name-field',
      'roaster-field',
      'origin-field',
      'roast-date-field',
      'amount-field',
      'save-button',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
    }
    for (final level in RoastLevel.values) {
      expect(find.widgetWithText(ChoiceChip, level.label), findsOneWidget);
    }
    expect(find.text('First bag'), findsOneWidget);
    expect(find.text('Save bean'), findsOneWidget);
    expect(_dateText(tester), 'Not set');
  });

  group('validation', () {
    testWidgets('a blank form asks for a name and saves nothing', (
      tester,
    ) async {
      await _pump(tester);

      await _submit(tester);

      expect(find.text('Required'), findsOneWidget);
      expect(_beans, isEmpty);
    });

    testWidgets('a name of only spaces is not accepted', (tester) async {
      await _pump(tester);

      await _type(tester, 'name-field', '    ');
      await _submit(tester);

      expect(find.text('Required'), findsOneWidget);
      expect(_beans, isEmpty);
    });

    testWidgets('a name over 60 characters is refused', (tester) async {
      await _pump(tester);

      await _type(tester, 'name-field', 'a' * 61);
      await _submit(tester);

      expect(find.text('Use 60 characters or fewer'), findsOneWidget);
      expect(_beans, isEmpty);
    });

    testWidgets('a long roaster or origin is refused', (tester) async {
      await _pump(tester);

      await _type(tester, 'name-field', 'Guji');
      await _type(tester, 'roaster-field', 'a' * 61);
      await _type(tester, 'origin-field', 'b' * 61);
      await _submit(tester);

      expect(find.text('Use 60 characters or fewer'), findsNWidgets(2));
      expect(_beans, isEmpty);
    });

    testWidgets('a bad bag size is refused', (tester) async {
      await _pump(tester);

      await _type(tester, 'name-field', 'Guji');
      await _type(tester, 'amount-field', '99999');
      await _submit(tester);

      expect(find.text('Use 1-5000 g'), findsOneWidget);
      expect(_beans, isEmpty);
    });

    testWidgets('the bag size field refuses letters', (tester) async {
      await _pump(tester);

      await _type(tester, 'amount-field', '2a5b0');

      expect(_text(tester, 'amount-field'), '250');
    });
  });

  group('adding a bean', () {
    testWidgets('a name alone is enough: a bean with one empty bag', (
      tester,
    ) async {
      await _pump(tester);

      await _type(tester, 'name-field', 'Guji Natural');
      await _submit(tester);

      expect(_beans, [const Bean(id: 'id-1', name: 'Guji Natural')]);
      expect(_bags, [Bag(id: 'id-2', beanId: 'id-1', addedAt: _now)]);
    });

    testWidgets('the bag belongs to the bean and is dated now', (tester) async {
      await _pump(tester);

      await _type(tester, 'name-field', 'Guji');
      await _submit(tester);

      expect(_bags.single.beanId, _beans.single.id);
      expect(_bags.single.addedAt, _now);
      expect(_bags.single.id, isNot(_beans.single.id));
    });

    testWidgets('trims text and saves blank optional fields as nothing', (
      tester,
    ) async {
      await _pump(tester);

      await _type(tester, 'name-field', '  Guji  ');
      await _type(tester, 'roaster-field', '  Onyx ');
      await _type(tester, 'origin-field', '   ');
      await _submit(tester);

      expect(_beans.single.name, 'Guji');
      expect(_beans.single.roaster, 'Onyx');
      expect(_beans.single.origin, isNull);
    });

    testWidgets(
      'saves every field: the coffee on the bean, the dates and size on the bag',
      (tester) async {
        await _pump(tester);

        await _type(tester, 'name-field', 'Guji Natural');
        await _type(tester, 'roaster-field', 'Onyx');
        await _type(tester, 'origin-field', 'Ethiopia');
        await tester.tap(find.text('Light'));
        await tester.pump();
        await _type(tester, 'amount-field', '250');
        await _openDatePicker(tester);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        await _submit(tester);

        expect(_beans, [
          const Bean(
            id: 'id-1',
            name: 'Guji Natural',
            roaster: 'Onyx',
            origin: 'Ethiopia',
            roastLevel: RoastLevel.light,
          ),
        ]);
        expect(_bags, [
          Bag(
            id: 'id-2',
            beanId: 'id-1',
            addedAt: _now,
            roastDate: DateTime(2026, 12, 1),
            sizeG: 250,
          ),
        ]);
      },
    );

    testWidgets('understands a comma in the bag size', (tester) async {
      await _pump(tester);

      await _type(tester, 'name-field', 'Guji');
      await _type(tester, 'amount-field', '340,5');
      await _submit(tester);

      expect(_bags.single.sizeG, 340.5);
    });

    testWidgets('no bag size is saved as nothing', (tester) async {
      await _pump(tester);

      await _type(tester, 'name-field', 'Guji');
      await _submit(tester);

      expect(_bags.single.sizeG, isNull);
    });
  });

  group('roast level', () {
    testWidgets('picking one selects it, tapping again clears it', (
      tester,
    ) async {
      await _pump(tester);

      await tester.tap(find.text('Dark'));
      await tester.pump();
      expect(_chipSelected(tester, 'Dark'), isTrue);

      await tester.tap(find.text('Light'));
      await tester.pump();
      expect(_chipSelected(tester, 'Dark'), isFalse);
      expect(_chipSelected(tester, 'Light'), isTrue);

      await tester.tap(find.text('Light'));
      await tester.pump();
      expect(_chipSelected(tester, 'Light'), isFalse);
    });

    testWidgets('is saved with the bean', (tester) async {
      await _pump(tester);

      await _type(tester, 'name-field', 'Guji');
      await tester.tap(find.text('Medium'));
      await _submit(tester);

      expect(_beans.single.roastLevel, RoastLevel.medium);
    });
  });

  group('roast date', () {
    testWidgets('picking today shows the date', (tester) async {
      await _pump(tester);

      await _openDatePicker(tester);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(_dateText(tester), 'Dec 1, 2026');
    });

    testWidgets('cancelling leaves it not set', (tester) async {
      await _pump(tester);

      await _openDatePicker(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(_dateText(tester), 'Not set');
    });

    testWidgets('a day after today cannot be chosen', (tester) async {
      await _pump(tester);

      await _openDatePicker(tester);
      await tester.tap(find.text('2')); // Dec 2 is in the future
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(_dateText(tester), 'Dec 1, 2026');
    });

    testWidgets('Clear takes the date away again', (tester) async {
      await _pump(tester);
      await _openDatePicker(tester);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('clear-date-button')));
      await tester.pump();

      expect(_dateText(tester), 'Not set');
      expect(find.byKey(const Key('clear-date-button')), findsNothing);
    });

    testWidgets('is saved on the bag without a time of day', (tester) async {
      await _pump(tester);

      await _type(tester, 'name-field', 'Guji');
      await _openDatePicker(tester);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await _submit(tester);

      final date = _bags.single.roastDate!;
      expect([date.hour, date.minute, date.second], [0, 0, 0]);
    });
  });

  group('editing', () {
    const stored = Bean(
      id: 'stored-bean',
      name: 'Guji Natural',
      roaster: 'Onyx',
      origin: 'Ethiopia',
      roastLevel: RoastLevel.light,
    );

    testWidgets('fills the coffee fields from the stored bean', (tester) async {
      await _pump(tester, initial: stored);

      expect(_text(tester, 'name-field'), 'Guji Natural');
      expect(_text(tester, 'roaster-field'), 'Onyx');
      expect(_text(tester, 'origin-field'), 'Ethiopia');
      expect(_chipSelected(tester, 'Light'), isTrue);
      expect(find.text('Save changes'), findsOneWidget);
    });

    testWidgets('has no roast date or bag size: bags are edited on their own', (
      tester,
    ) async {
      await _pump(tester, initial: stored);

      expect(find.byKey(const Key('roast-date-field')), findsNothing);
      expect(find.byKey(const Key('amount-field')), findsNothing);
      expect(find.text('First bag'), findsNothing);
    });

    testWidgets('leaves fields empty for values the bean does not have', (
      tester,
    ) async {
      await _pump(
        tester,
        initial: const Bean(id: 'a', name: 'Guji'),
      );

      expect(_text(tester, 'roaster-field'), isEmpty);
      expect(_text(tester, 'origin-field'), isEmpty);
      for (final level in RoastLevel.values) {
        expect(_chipSelected(tester, level.label), isFalse);
      }
    });

    testWidgets('submitting unchanged hands back an equal bean and no bag', (
      tester,
    ) async {
      await _pump(tester, initial: stored);

      await _submit(tester);

      expect(_beans, [stored]);
      expect(_bags, isEmpty);
    });

    testWidgets('keeps the original id, not a new one', (tester) async {
      await _pump(tester, initial: stored);

      await _type(tester, 'name-field', 'Renamed');
      await _submit(tester);

      expect(_beans.single.id, 'stored-bean');
      expect(_beans.single.name, 'Renamed');
    });

    testWidgets('saves changed values', (tester) async {
      await _pump(tester, initial: stored);

      await _type(tester, 'roaster-field', 'Tim Wendelboe');
      await tester.tap(find.text('Dark'));
      await _submit(tester);

      expect(_beans.single.roaster, 'Tim Wendelboe');
      expect(_beans.single.roastLevel, RoastLevel.dark);
    });

    testWidgets('emptying an optional field clears it', (tester) async {
      await _pump(tester, initial: stored);

      await _type(tester, 'roaster-field', '');
      await _type(tester, 'origin-field', '');
      await _submit(tester);

      expect(_beans.single.roaster, isNull);
      expect(_beans.single.origin, isNull);
    });

    testWidgets('tapping the chosen roast level clears it', (tester) async {
      await _pump(tester, initial: stored);

      await tester.tap(find.text('Light'));
      await _submit(tester);

      expect(_beans.single.roastLevel, isNull);
    });

    testWidgets('still requires a name', (tester) async {
      await _pump(tester, initial: stored);

      await _type(tester, 'name-field', '');
      await _submit(tester);

      expect(find.text('Required'), findsOneWidget);
      expect(_beans, isEmpty);
    });
  });

  group('when saving fails', () {
    testWidgets('shows an error, keeps the entries and allows another try', (
      tester,
    ) async {
      await _pump(tester, onSubmit: (_, _) => Future.error(StateError('nope')));

      await _type(tester, 'name-field', 'Guji');
      await _submit(tester);

      expect(find.text('Could not save the bean. Try again.'), findsOneWidget);
      expect(_text(tester, 'name-field'), 'Guji');
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('save-button')))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('a second tap while saving does not save twice', (
      tester,
    ) async {
      final completer = Completer<void>();
      var calls = 0;
      await _pump(
        tester,
        onSubmit: (_, _) async {
          calls++;
          await completer.future;
        },
      );

      await _type(tester, 'name-field', 'Guji');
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
      completer.complete();
      await tester.pumpAndSettle();

      expect(calls, 1);
    });
  });
}
