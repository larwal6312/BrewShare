import 'package:brewshare/features/teas/data/tea_providers.dart';

import '../../../helpers/fake_tea_repository.dart';

import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/log/data/shot_timer.dart';
import 'package:brewshare/features/log/ui/brew_form.dart';
import 'package:brewshare/features/log/ui/shot_timer_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';
import '../data/shot_timer_test.dart' show FakeScreenAwake;

late DateTime _now;
late FakeScreenAwake _awake;
late List<Brew> _saved;

Future<void> _pump(WidgetTester tester, {bool form = false}) async {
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
        brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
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
              : const ShotTimerCard(),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _run(WidgetTester tester, Duration d) async {
  _now = _now.add(d);
  await tester.pump(const Duration(milliseconds: 250));
}

String _display(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('timer-display'))).data!;

Color? _color(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('timer-display'))).style?.color;

String _timeField(WidgetTester tester) => tester
    .widget<TextFormField>(find.byKey(const Key('time-field')))
    .controller!
    .text;

void main() {
  group('the card', () {
    testWidgets('starts at 0:00 with the target and a Start button', (
      tester,
    ) async {
      await _pump(tester);

      expect(_display(tester), '0:00');
      expect(find.text('Target 25–30 s'), findsOneWidget);
      expect(find.byKey(const Key('timer-start-button')), findsOneWidget);
      expect(find.byKey(const Key('timer-stop-button')), findsNothing);
      expect(find.byKey(const Key('timer-reset-button')), findsNothing);
    });

    testWidgets('counts up while running and offers Stop', (tester) async {
      await _pump(tester);

      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 7));

      expect(_display(tester), '0:07');
      expect(find.byKey(const Key('timer-stop-button')), findsOneWidget);
      expect(find.byKey(const Key('timer-start-button')), findsNothing);
    });

    testWidgets('Stop freezes the time and offers Reset and Start again', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 27));

      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 30));

      expect(_display(tester), '0:27');
      expect(find.byKey(const Key('timer-reset-button')), findsOneWidget);
      expect(find.text('Start again'), findsOneWidget);
    });

    testWidgets('Reset goes back to 0:00', (tester) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 12));
      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('timer-reset-button')));
      await tester.pump();

      expect(_display(tester), '0:00');
      expect(find.text('Start'), findsOneWidget);
    });

    testWidgets('Start again begins a new shot', (tester) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 20));
      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 3));

      expect(_display(tester), '0:03');
    });

    testWidgets('keeps the screen on only while running', (tester) async {
      await _pump(tester);

      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      expect(_awake.calls, ['on']);

      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();
      expect(_awake.calls, ['on', 'off']);
    });

    testWidgets('shows minutes past 60 seconds', (tester) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();

      await _run(tester, const Duration(seconds: 65));

      expect(_display(tester), '1:05');
    });
  });

  group('target feedback', () {
    testWidgets('a shot in the window is green and "On target"', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 28));
      expect(_color(tester), const Color(0xFF4C8C5A), reason: 'while running');

      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();

      expect(find.text('On target · 25–30 s'), findsOneWidget);
      expect(_color(tester), const Color(0xFF4C8C5A));
    });

    testWidgets('a short shot is flagged once stopped, not while running', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 18));
      final running = _color(tester);

      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();

      expect(find.text('Under target · 25–30 s'), findsOneWidget);
      expect(_color(tester), isNot(running));
      expect(_color(tester), isNot(const Color(0xFF4C8C5A)));
    });

    testWidgets('a long shot turns amber and says "Over target"', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 35));
      expect(_color(tester), isNot(const Color(0xFF4C8C5A)));

      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();

      expect(find.text('Over target · 25–30 s'), findsOneWidget);
    });
  });

  group('in the form', () {
    testWidgets('the form shows the timer above the Bean field', (
      tester,
    ) async {
      await _pump(tester, form: true);

      expect(find.byKey(const Key('shot-timer')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('shot-timer'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('dose-field'))).dy),
      );
    });

    testWidgets('a form without showTimer has no timer', (tester) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
            teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
            beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BrewForm(submitLabel: 'Save', onSubmit: (_) async {}),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('shot-timer')), findsNothing);
    });

    testWidgets('stopping fills in the Time field in whole seconds', (
      tester,
    ) async {
      await _pump(tester, form: true);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 27, milliseconds: 800));

      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();

      expect(_timeField(tester), '27');
    });

    testWidgets('the time can still be changed by hand', (tester) async {
      await _pump(tester, form: true);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 27));
      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();

      await tester.enterText(find.byKey(const Key('time-field')), '29');

      expect(_timeField(tester), '29');
    });

    testWidgets('a stop under a second leaves the field alone', (tester) async {
      await _pump(tester, form: true);
      await tester.enterText(find.byKey(const Key('time-field')), '26');
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(milliseconds: 400));

      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();

      expect(_timeField(tester), '26');
    });

    testWidgets('the timed shot is saved with its time', (tester) async {
      await _pump(tester, form: true);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 28));
      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('dose-field')), '18');
      await tester.enterText(find.byKey(const Key('yield-field')), '36');

      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(_saved, hasLength(1));
      expect(_saved.single.espresso!.shotTimeS, 28);
    });

    testWidgets('saving resets the timer for the next shot', (tester) async {
      await _pump(tester, form: true);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 28));
      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('dose-field')), '18');
      await tester.enterText(find.byKey(const Key('yield-field')), '36');

      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(_display(tester), '0:00');
      expect(_timeField(tester), isEmpty);
    });

    testWidgets('the timer keeps running if the form is rebuilt', (
      tester,
    ) async {
      await _pump(tester, form: true);
      await tester.tap(find.byKey(const Key('timer-start-button')));
      await tester.pump();
      await _run(tester, const Duration(seconds: 5));

      await tester.enterText(find.byKey(const Key('dose-field')), '18');
      await _run(tester, const Duration(seconds: 4));

      expect(_display(tester), '0:09');
    });
  });
}
