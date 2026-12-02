import 'dart:async';

import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/ui/bag_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 1, 9, 30);

late List<Bag> _submitted;

Future<void> _pump(
  WidgetTester tester, {
  Bag? initial,
  Future<void> Function(Bag)? onSubmit,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  _submitted = [];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        nowProvider.overrideWithValue(() => _now),
        idGeneratorProvider.overrideWithValue(() => 'new-bag'),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: BagForm(
            beanId: 'bean-1',
            initial: initial,
            submitLabel: initial == null ? 'Save bag' : 'Save changes',
            onSubmit: onSubmit ?? (b) async => _submitted.add(b),
          ),
        ),
      ),
    ),
  );
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
}

String _size(WidgetTester tester) => tester
    .widget<TextFormField>(find.byKey(const Key('amount-field')))
    .controller!
    .text;

String _dateText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('roast-date-text'))).data!;

Future<void> _pickToday(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('roast-date-field')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  group('adding a bag', () {
    testWidgets('shows the roast date, the size and the button label', (
      tester,
    ) async {
      await _pump(tester);

      expect(find.byKey(const Key('roast-date-field')), findsOneWidget);
      expect(find.byKey(const Key('amount-field')), findsOneWidget);
      expect(find.text('Save bag'), findsOneWidget);
      expect(_dateText(tester), 'Not set');
    });

    testWidgets('both fields are optional: an empty bag can be saved', (
      tester,
    ) async {
      await _pump(tester);

      await _submit(tester);

      expect(_submitted, [Bag(id: 'new-bag', beanId: 'bean-1', addedAt: _now)]);
    });

    testWidgets('saves the roast date and size on a bag of the given bean', (
      tester,
    ) async {
      await _pump(tester);

      await _pickToday(tester);
      await tester.enterText(find.byKey(const Key('amount-field')), '340');
      await _submit(tester);

      expect(_submitted, [
        Bag(
          id: 'new-bag',
          beanId: 'bean-1',
          addedAt: _now,
          roastDate: DateTime(2026, 12, 1),
          sizeG: 340,
        ),
      ]);
    });

    testWidgets('understands a comma in the size', (tester) async {
      await _pump(tester);

      await tester.enterText(find.byKey(const Key('amount-field')), '340,5');
      await _submit(tester);

      expect(_submitted.single.sizeG, 340.5);
    });

    testWidgets('a bad size is refused', (tester) async {
      await _pump(tester);

      await tester.enterText(find.byKey(const Key('amount-field')), '99999');
      await _submit(tester);

      expect(find.text('Use 1-5000 g'), findsOneWidget);
      expect(_submitted, isEmpty);
    });

    testWidgets('Clear removes a chosen date', (tester) async {
      await _pump(tester);
      await _pickToday(tester);

      await tester.tap(find.byKey(const Key('clear-date-button')));
      await _submit(tester);

      expect(_submitted.single.roastDate, isNull);
    });
  });

  group('editing a bag', () {
    final stored = Bag(
      id: 'stored-bag',
      beanId: 'bean-1',
      addedAt: DateTime(2026, 11, 22, 8),
      roastDate: DateTime(2026, 11, 20),
      sizeG: 340.5,
    );

    testWidgets('fills the date and the exact size', (tester) async {
      await _pump(tester, initial: stored);

      expect(_dateText(tester), 'Nov 20, 2026');
      expect(_size(tester), '340.5');
      expect(find.text('Save changes'), findsOneWidget);
    });

    testWidgets('shows a whole size without a stray .0', (tester) async {
      await _pump(
        tester,
        initial: Bag(id: 'g', beanId: 'bean-1', addedAt: _now, sizeG: 250),
      );

      expect(_size(tester), '250');
    });

    testWidgets('submitting unchanged hands back an equal bag', (tester) async {
      await _pump(tester, initial: stored);

      await _submit(tester);

      expect(_submitted, [stored]);
    });

    testWidgets('keeps the id and added time, not new ones', (tester) async {
      await _pump(tester, initial: stored);

      await tester.enterText(find.byKey(const Key('amount-field')), '1000');
      await _submit(tester);

      expect(_submitted.single.id, 'stored-bag');
      expect(_submitted.single.addedAt, DateTime(2026, 11, 22, 8));
      expect(_submitted.single.sizeG, 1000);
    });

    testWidgets('emptying the size or clearing the date removes them', (
      tester,
    ) async {
      await _pump(tester, initial: stored);

      await tester.enterText(find.byKey(const Key('amount-field')), '');
      await tester.tap(find.byKey(const Key('clear-date-button')));
      await _submit(tester);

      expect(_submitted.single.sizeG, isNull);
      expect(_submitted.single.roastDate, isNull);
    });
  });

  group('when saving fails', () {
    testWidgets('shows an error, keeps the entries and allows another try', (
      tester,
    ) async {
      await _pump(tester, onSubmit: (_) => Future.error(StateError('nope')));

      await tester.enterText(find.byKey(const Key('amount-field')), '250');
      await _submit(tester);

      expect(find.text('Could not save the bag. Try again.'), findsOneWidget);
      expect(_size(tester), '250');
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
        onSubmit: (_) async {
          calls++;
          await completer.future;
        },
      );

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
