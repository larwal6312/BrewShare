import 'package:brewshare/features/teas/data/tea_providers.dart';

import '../../../helpers/fake_tea_repository.dart';

import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/log/data/shot_timer.dart';
import 'package:brewshare/features/log/ui/brew_form.dart';
import 'package:brewshare/features/log/ui/pour_over_timer_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';
import '../data/shot_timer_test.dart' show FakeScreenAwake;

late DateTime _now;
late FakeScreenAwake _awake;
late List<Brew> _saved;

/// A pour-over logged earlier, so the form opens on pour-over.
final _earlierPourOver = Brew(
  id: 'earlier',
  brewedAt: DateTime(2026, 11, 30, 8),
  doseG: 15,
  details: const PourOverDetails(waterG: 250),
);

Future<void> _pump(
  WidgetTester tester, {
  bool form = false,
  int bloomSeconds = 45,
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _now = DateTime(2026, 12, 1, 8);
  _awake = FakeScreenAwake();
  _saved = [];
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        nowProvider.overrideWithValue(() => _now),
        screenAwakeProvider.overrideWithValue(_awake),
        brewRepositoryProvider.overrideWithValue(
          FakeBrewRepository([_earlierPourOver]),
        ),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: form
              ? BrewForm(
                  submitLabel: 'Save brew',
                  resetAfterSubmit: true,
                  showTimer: true,
                  onSubmit: (b) async => _saved.add(b),
                )
              : PourOverTimerCard(bloomSeconds: bloomSeconds),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _run(WidgetTester tester, Duration d) async {
  _now = _now.add(d);
  await tester.pump(const Duration(milliseconds: 250));
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pump();
}

String _display(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('timer-display'))).data!;

String _note(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('timer-note'))).data!;

Color? _color(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('timer-display'))).style?.color;

String _field(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

void main() {
  group('the card', () {
    testWidgets('starts at 0:00 with the bloom mark and a Start button', (
      tester,
    ) async {
      await _pump(tester);

      expect(_display(tester), '0:00');
      expect(_note(tester), 'Bloom until 0:45');
      expect(find.byKey(const Key('timer-start-button')), findsOneWidget);
      expect(find.byKey(const Key('timer-stop-button')), findsNothing);
      expect(find.byKey(const Key('timer-reset-button')), findsNothing);
    });

    testWidgets('marks the bloom time it is given', (tester) async {
      await _pump(tester, bloomSeconds: 30);

      expect(_note(tester), 'Bloom until 0:30');
    });

    testWidgets('counts up past a minute while running', (tester) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');

      await _run(tester, const Duration(seconds: 7));
      expect(_display(tester), '0:07');

      await _run(tester, const Duration(minutes: 2, seconds: 3));
      expect(_display(tester), '2:10');
      expect(find.byKey(const Key('timer-stop-button')), findsOneWidget);
    });

    testWidgets('during the bloom it says so in the accent colour', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 20));

      final theme = Theme.of(tester.element(find.byType(PourOverTimerCard)));
      expect(_note(tester), 'Bloom until 0:45');
      expect(_color(tester), theme.colorScheme.secondary);
    });

    testWidgets('after the bloom it says to pour', (tester) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 45));

      final theme = Theme.of(tester.element(find.byType(PourOverTimerCard)));
      expect(_note(tester), 'Bloom done at 0:45 · pour');
      expect(_color(tester), theme.colorScheme.onSurface);
    });

    testWidgets('Stop freezes the total and offers Reset and Start again', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 190));
      await _tap(tester, 'timer-stop-button');

      await _run(tester, const Duration(seconds: 30));
      expect(_display(tester), '3:10', reason: 'frozen');
      expect(_note(tester), 'Total time · bloom until 0:45');
      expect(find.byKey(const Key('timer-reset-button')), findsOneWidget);
      expect(find.text('Start again'), findsOneWidget);
    });

    testWidgets('Reset goes back to 0:00', (tester) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 60));
      await _tap(tester, 'timer-stop-button');

      await _tap(tester, 'timer-reset-button');

      expect(_display(tester), '0:00');
      expect(_note(tester), 'Bloom until 0:45');
    });

    testWidgets('keeps the screen on only while running', (tester) async {
      await _pump(tester);

      await _tap(tester, 'timer-start-button');
      expect(_awake.calls, ['on']);

      await _run(tester, const Duration(seconds: 5));
      await _tap(tester, 'timer-stop-button');
      expect(_awake.calls, ['on', 'off']);
    });
  });

  group('in the form', () {
    testWidgets('pour-over shows this timer, espresso the shot timer', (
      tester,
    ) async {
      await _pump(tester, form: true);

      expect(find.byKey(const Key('pour-over-timer')), findsOneWidget);
      expect(find.byKey(const Key('shot-timer')), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(const Key('pour-over-timer'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('dose-field'))).dy),
      );

      await tester.tap(find.byKey(const Key('method-espresso')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('shot-timer')), findsOneWidget);
      expect(find.byKey(const Key('pour-over-timer')), findsNothing);
    });

    testWidgets('the bloom mark follows the Bloom time field', (tester) async {
      await _pump(tester, form: true);

      await tester.enterText(find.byKey(const Key('bloom-time-field')), '35');
      await tester.pump();
      expect(_note(tester), 'Bloom until 0:35');

      await tester.enterText(find.byKey(const Key('bloom-time-field')), '');
      await tester.pump();
      expect(_note(tester), 'Bloom until 0:45', reason: 'back to the default');

      await tester.enterText(find.byKey(const Key('bloom-time-field')), '999');
      await tester.pump();
      expect(_note(tester), 'Bloom until 0:45', reason: 'not a real bloom');
    });

    testWidgets('stopping fills in the total time, not the shot time', (
      tester,
    ) async {
      await _pump(tester, form: true);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 190, milliseconds: 800));
      await _tap(tester, 'timer-stop-button');

      expect(_field(tester, 'total-time-field'), '190');

      await tester.tap(find.byKey(const Key('method-espresso')));
      await tester.pumpAndSettle();
      expect(_field(tester, 'time-field'), isEmpty);
    });

    testWidgets('a stop under a second leaves the field alone', (tester) async {
      await _pump(tester, form: true);
      await tester.enterText(find.byKey(const Key('total-time-field')), '200');
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(milliseconds: 400));
      await _tap(tester, 'timer-stop-button');

      expect(_field(tester, 'total-time-field'), '200');
    });

    testWidgets('the timed pour-over is saved with its total time', (
      tester,
    ) async {
      await _pump(tester, form: true);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 185));
      await _tap(tester, 'timer-stop-button');

      await tester.enterText(find.byKey(const Key('dose-field')), '15');
      await tester.enterText(find.byKey(const Key('water-field')), '250');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(
        _saved.single.details,
        const PourOverDetails(waterG: 250, totalTimeS: 185),
      );
    });

    testWidgets('saving resets the timer for the next brew', (tester) async {
      await _pump(tester, form: true);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 185));
      await _tap(tester, 'timer-stop-button');
      await tester.enterText(find.byKey(const Key('dose-field')), '15');
      await tester.enterText(find.byKey(const Key('water-field')), '250');

      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(_display(tester), '0:00');
      expect(_field(tester, 'total-time-field'), isEmpty);
    });

    testWidgets('each method keeps its own timer', (tester) async {
      await _pump(tester, form: true);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 60));
      await _tap(tester, 'timer-stop-button');

      await tester.tap(find.byKey(const Key('method-espresso')));
      await tester.pumpAndSettle();
      expect(_display(tester), '0:00', reason: 'the shot timer is unused');

      await tester.tap(find.byKey(const Key('method-pourOver')));
      await tester.pumpAndSettle();
      expect(_display(tester), '1:00');
    });
  });
}
