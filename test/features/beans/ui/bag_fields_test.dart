import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/features/beans/ui/bag_fields.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 1, 9, 30);

Future<void> _pumpDate(
  WidgetTester tester, {
  DateTime? value,
  ValueChanged<DateTime?>? onChanged,
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [nowProvider.overrideWithValue(() => _now)],
    child: MaterialApp(
      home: Scaffold(
        body: RoastDateField(value: value, onChanged: onChanged ?? (_) {}),
      ),
    ),
  ),
);

String _dateText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('roast-date-text'))).data!;

void main() {
  group('RoastDateField', () {
    testWidgets('says "Not set" without a date', (tester) async {
      await _pumpDate(tester);

      expect(_dateText(tester), 'Not set');
      expect(find.byKey(const Key('clear-date-button')), findsNothing);
    });

    testWidgets('shows the date, with a Clear button', (tester) async {
      await _pumpDate(tester, value: DateTime(2026, 11, 20));

      expect(_dateText(tester), 'Nov 20, 2026');
      expect(find.byKey(const Key('clear-date-button')), findsOneWidget);
    });

    testWidgets('picking today reports today, with no time of day', (
      tester,
    ) async {
      DateTime? picked;
      await _pumpDate(tester, onChanged: (d) => picked = d);

      await tester.tap(find.byKey(const Key('roast-date-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(picked, DateTime(2026, 12, 1));
    });

    testWidgets('cancelling reports nothing', (tester) async {
      var calls = 0;
      await _pumpDate(tester, onChanged: (_) => calls++);

      await tester.tap(find.byKey(const Key('roast-date-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(calls, 0);
    });

    testWidgets('a day after today cannot be chosen', (tester) async {
      DateTime? picked;
      await _pumpDate(tester, onChanged: (d) => picked = d);

      await tester.tap(find.byKey(const Key('roast-date-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(picked, DateTime(2026, 12, 1), reason: 'Dec 2 is in the future');
    });

    testWidgets(
      'opens on the current date, so you can pick another day nearby',
      (tester) async {
        DateTime? picked;
        await _pumpDate(
          tester,
          value: DateTime(2026, 11, 20),
          onChanged: (d) => picked = d,
        );

        await tester.tap(find.byKey(const Key('roast-date-field')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('25'));
        await tester.pump();
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        expect(picked, DateTime(2026, 11, 25));
      },
    );

    testWidgets('Clear reports null', (tester) async {
      DateTime? picked = DateTime(2000);
      await _pumpDate(
        tester,
        value: DateTime(2026, 11, 20),
        onChanged: (d) => picked = d,
      );

      await tester.tap(find.byKey(const Key('clear-date-button')));

      expect(picked, isNull);
    });
  });

  group('BagSizeField', () {
    Future<TextEditingController> pumpSize(WidgetTester tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(child: BagSizeField(controller: controller)),
          ),
        ),
      );
      return controller;
    }

    testWidgets('is labelled Bag size, in grams', (tester) async {
      await pumpSize(tester);

      expect(find.text('Bag size'), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.suffixText, 'g');
    });

    testWidgets('accepts digits, a dot and a comma', (tester) async {
      final controller = await pumpSize(tester);

      await tester.enterText(find.byKey(const Key('amount-field')), '340,5');

      expect(controller.text, '340,5');
    });

    testWidgets('refuses letters', (tester) async {
      final controller = await pumpSize(tester);

      await tester.enterText(find.byKey(const Key('amount-field')), '2a5b0');

      expect(controller.text, '250');
    });

    testWidgets('is optional, but not out of range', (tester) async {
      await pumpSize(tester);
      final field = find.byKey(const Key('amount-field'));
      final state = tester.state<FormFieldState<String>>(field);

      await tester.enterText(field, '');
      expect(state.validate(), isTrue);

      await tester.enterText(field, '99999');
      expect(state.validate(), isFalse);
      await tester.pump();
      expect(find.text('Use 1-5000 g'), findsOneWidget);
    });
  });
}
