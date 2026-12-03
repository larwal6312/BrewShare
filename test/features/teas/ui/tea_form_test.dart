import 'dart:async';

import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/ui/tea_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _stored = Tea(
  id: 't1',
  name: 'Da Hong Pao',
  type: TeaType.oolong,
  vendor: 'Yunnan Sourcing',
  origin: 'Wuyi, China',
  harvestYear: 2024,
);

/// Every tea the form handed over.
final _submitted = <Tea>[];

Future<void> _pump(
  WidgetTester tester, {
  Tea? initial,
  Future<void> Function(Tea)? onSubmit,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  _submitted.clear();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        idGeneratorProvider.overrideWithValue(() => 'new-tea'),
        nowProvider.overrideWithValue(() => DateTime(2026, 12, 3)),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: TeaForm(
            initial: initial,
            submitLabel: 'Save',
            onSubmit: onSubmit ?? (tea) async => _submitted.add(tea),
          ),
        ),
      ),
    ),
  );
}

Finder _field(String key) => find.byKey(Key(key));

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(_field(key)).controller!.text;

Future<void> _save(WidgetTester tester) async {
  await tester.tap(_field('save-button'));
  await tester.pumpAndSettle();
}

ChoiceChip _chip(WidgetTester tester, TeaType type) =>
    tester.widget<ChoiceChip>(_field('type-${type.name}'));

void main() {
  group('a new tea', () {
    testWidgets('starts empty with no type picked', (tester) async {
      await _pump(tester);

      for (final key in [
        'name-field',
        'vendor-field',
        'origin-field',
        'year-field',
      ]) {
        expect(_text(tester, key), '', reason: key);
      }
      for (final type in TeaType.values) {
        expect(_chip(tester, type).selected, isFalse, reason: type.name);
      }
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('offers a chip for every tea type', (tester) async {
      await _pump(tester);

      for (final type in TeaType.values) {
        expect(find.text(type.label), findsOneWidget);
      }
    });

    testWidgets('with only a name, saves just the name and a new id', (
      tester,
    ) async {
      await _pump(tester);

      await tester.enterText(_field('name-field'), '  Sencha  ');
      await _save(tester);

      expect(_submitted, [const Tea(id: 'new-tea', name: 'Sencha')]);
    });

    testWidgets('saves every field', (tester) async {
      await _pump(tester);

      await tester.enterText(_field('name-field'), 'Da Hong Pao');
      await tester.tap(find.text('Oolong'));
      await tester.enterText(_field('vendor-field'), ' Yunnan Sourcing ');
      await tester.enterText(_field('origin-field'), 'Wuyi, China');
      await tester.enterText(_field('year-field'), '2024');
      await _save(tester);

      expect(_submitted, [_stored.copyWith(id: 'new-tea')]);
    });

    testWidgets('picking a type twice unpicks it', (tester) async {
      await _pump(tester);

      await tester.enterText(_field('name-field'), 'Sencha');
      await tester.tap(find.text('Green'));
      await tester.pump();
      expect(_chip(tester, TeaType.green).selected, isTrue);

      await tester.tap(find.text('Green'));
      await _save(tester);

      expect(_submitted.single.type, isNull);
    });

    testWidgets('picking another type replaces the first', (tester) async {
      await _pump(tester);

      await tester.enterText(_field('name-field'), 'Assam');
      await tester.tap(find.text('Green'));
      await tester.tap(find.text('Black'));
      await _save(tester);

      expect(_submitted.single.type, TeaType.black);
    });
  });

  group('checks the input', () {
    testWidgets('a name is required', (tester) async {
      await _pump(tester);

      await _save(tester);

      expect(find.text('Required'), findsOneWidget);
      expect(_submitted, isEmpty);
    });

    testWidgets('vendor and origin are limited to 60 characters', (
      tester,
    ) async {
      await _pump(tester);

      await tester.enterText(_field('name-field'), 'Sencha');
      await tester.enterText(_field('vendor-field'), 'a' * 61);
      await tester.enterText(_field('origin-field'), 'b' * 61);
      await _save(tester);

      expect(find.text('Use 60 characters or fewer'), findsNWidgets(2));
      expect(_submitted, isEmpty);
    });

    testWidgets('a harvest year in the future is refused', (tester) async {
      await _pump(tester);

      await tester.enterText(_field('name-field'), 'Sencha');
      await tester.enterText(_field('year-field'), '2027');
      await _save(tester);

      expect(find.text('Use 1900-2026'), findsOneWidget);
      expect(_submitted, isEmpty);
    });

    testWidgets('the harvest year takes digits only', (tester) async {
      await _pump(tester);

      await tester.enterText(_field('year-field'), '20-2a4');

      expect(_text(tester, 'year-field'), '2024');
      final field = tester.widget<TextField>(
        find.descendant(
          of: _field('year-field'),
          matching: find.byType(TextField),
        ),
      );
      expect(field.keyboardType, TextInputType.number);
    });
  });

  group('editing a tea', () {
    testWidgets('starts with its values filled in', (tester) async {
      await _pump(tester, initial: _stored);

      expect(_text(tester, 'name-field'), 'Da Hong Pao');
      expect(_text(tester, 'vendor-field'), 'Yunnan Sourcing');
      expect(_text(tester, 'origin-field'), 'Wuyi, China');
      expect(_text(tester, 'year-field'), '2024');
      expect(_chip(tester, TeaType.oolong).selected, isTrue);
    });

    testWidgets('keeps its id', (tester) async {
      await _pump(tester, initial: _stored);

      await tester.enterText(_field('name-field'), 'Rou Gui');
      await _save(tester);

      expect(_submitted, [_stored.copyWith(name: 'Rou Gui')]);
    });

    testWidgets('can clear every optional field', (tester) async {
      await _pump(tester, initial: _stored);

      await tester.enterText(_field('vendor-field'), '');
      await tester.enterText(_field('origin-field'), '  ');
      await tester.enterText(_field('year-field'), '');
      await tester.tap(find.text('Oolong'));
      await _save(tester);

      expect(_submitted, [const Tea(id: 't1', name: 'Da Hong Pao')]);
    });
  });

  group('saving', () {
    testWidgets('shows an error and keeps the input when saving fails', (
      tester,
    ) async {
      await _pump(tester, onSubmit: (_) => Future.error(StateError('disk')));

      await tester.enterText(_field('name-field'), 'Sencha');
      await _save(tester);

      expect(find.text('Could not save the tea. Try again.'), findsOneWidget);
      expect(_text(tester, 'name-field'), 'Sencha');
      final button = tester.widget<FilledButton>(_field('save-button'));
      expect(button.onPressed, isNotNull, reason: 'can try again');
    });

    testWidgets('the button is off while saving, so one tap saves once', (
      tester,
    ) async {
      final done = Completer<void>();
      var calls = 0;
      await _pump(
        tester,
        onSubmit: (_) {
          calls++;
          return done.future;
        },
      );

      await tester.enterText(_field('name-field'), 'Sencha');
      await tester.tap(_field('save-button'));
      await tester.pump();

      expect(
        tester.widget<FilledButton>(_field('save-button')).onPressed,
        isNull,
      );
      await tester.tap(_field('save-button'));
      await tester.pump();
      expect(calls, 1);

      done.complete();
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilledButton>(_field('save-button')).onPressed,
        isNotNull,
      );
    });
  });
}
