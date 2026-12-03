import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/log/data/shot_timer.dart';
import 'package:brewshare/features/log/data/steep_timer.dart';
import 'package:brewshare/features/log/ui/brew_form.dart';
import 'package:brewshare/features/log/ui/steep_timer_card.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_tea_repository.dart';
import '../data/shot_timer_test.dart' show FakeScreenAwake;
import '../data/steep_timer_test.dart' show FakeSteepAlert;

late DateTime _now;
late FakeScreenAwake _awake;
late FakeSteepAlert _alert;
late List<Brew> _saved;

const _sencha = Tea(id: 'tea-1', name: 'Sencha', type: TeaType.green);
const _mystery = Tea(id: 'tea-2', name: 'Mystery');

/// A tea logged earlier, so the form opens on tea with [_sencha].
Brew _earlierTea(String teaId) => Brew(
  id: 'earlier',
  brewedAt: DateTime(2026, 12, 2, 8),
  doseG: 3,
  details: const TeaDetails(waterG: 200),
  teaId: teaId,
);

Future<void> _pump(
  WidgetTester tester, {
  bool form = false,
  int targetSeconds = 120,
  String? basis,
  String lastTeaId = 'tea-1',
}) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _now = DateTime(2026, 12, 3, 16);
  _awake = FakeScreenAwake();
  _alert = FakeSteepAlert();
  _saved = [];
  var next = 0;
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        nowProvider.overrideWithValue(() => _now),
        idGeneratorProvider.overrideWithValue(() => 'id-${++next}'),
        screenAwakeProvider.overrideWithValue(_awake),
        steepAlertProvider.overrideWithValue(_alert),
        brewRepositoryProvider.overrideWithValue(
          FakeBrewRepository([_earlierTea(lastTeaId)]),
        ),
        teaRepositoryProvider.overrideWithValue(
          FakeTeaRepository([_sencha, _mystery]),
        ),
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
              : SteepTimerCard(targetSeconds: targetSeconds, basis: basis),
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

ColorScheme _scheme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(SteepTimerCard))).colorScheme;

String _field(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

void main() {
  group('the card', () {
    testWidgets('shows the time to steep and a Start button', (tester) async {
      await _pump(tester, targetSeconds: 150);

      expect(_display(tester), '2:30');
      expect(_note(tester), 'Steep 2:30');
      expect(find.byKey(const Key('timer-start-button')), findsOneWidget);
      expect(find.byKey(const Key('timer-stop-button')), findsNothing);
      expect(find.byKey(const Key('timer-reset-button')), findsNothing);
    });

    testWidgets('says where an untyped time came from', (tester) async {
      await _pump(tester, basis: 'usual for green tea');

      expect(_note(tester), 'Steep 2:00 · usual for green tea');
    });

    testWidgets('counts down while running', (tester) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');
      expect(_display(tester), '2:00');

      await _run(tester, const Duration(seconds: 7));
      expect(_display(tester), '1:53');
      expect(_note(tester), 'Steeping · 2:00');
      expect(_color(tester), _scheme(tester).onSurface);
      expect(find.byKey(const Key('timer-stop-button')), findsOneWidget);
    });

    testWidgets('alerts at 0:00 and says it is ready', (tester) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');

      await _run(tester, const Duration(seconds: 119));
      expect(_alert.rings, 0);

      await _run(tester, const Duration(seconds: 1));
      expect(_display(tester), '0:00');
      expect(_note(tester), 'Ready');
      expect(_alert.rings, 1);
    });

    testWidgets('keeps counting past 0:00 in red', (tester) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');

      await _run(tester, const Duration(seconds: 125));
      expect(_display(tester), '+0:05');
      expect(_note(tester), 'Over by 0:05');
      expect(_color(tester), _scheme(tester).error);
      expect(_alert.rings, 1, reason: 'only once');
    });

    testWidgets('Stop shows how long it steeped', (tester) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 100));
      await _tap(tester, 'timer-stop-button');

      await _run(tester, const Duration(seconds: 30));
      expect(_display(tester), '1:40', reason: 'frozen');
      expect(_note(tester), 'Steeped · target 2:00');
      expect(_color(tester), _scheme(tester).onSurface);
      expect(find.byKey(const Key('timer-reset-button')), findsOneWidget);
      expect(find.text('Start again'), findsOneWidget);
    });

    testWidgets('an over-steep stays red after Stop', (tester) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 130));
      await _tap(tester, 'timer-stop-button');

      expect(_display(tester), '2:10');
      expect(_note(tester), 'Over by 0:10 · target 2:00');
      expect(_color(tester), _scheme(tester).error);
    });

    testWidgets('Reset goes back to the full time', (tester) async {
      await _pump(tester);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 60));
      await _tap(tester, 'timer-stop-button');

      await _tap(tester, 'timer-reset-button');

      expect(_display(tester), '2:00');
      expect(_note(tester), 'Steep 2:00');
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
    testWidgets('tea shows the steep timer above the fields', (tester) async {
      await _pump(tester, form: true);

      expect(find.byType(SteepTimerCard), findsOneWidget);
      expect(find.byKey(const Key('shot-timer')), findsNothing);
      expect(find.byKey(const Key('pour-over-timer')), findsNothing);
      expect(
        tester.getTopLeft(find.byType(SteepTimerCard)).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('tea-field'))).dy),
      );

      await tester.tap(find.byKey(const Key('method-espresso')));
      await tester.pumpAndSettle();
      expect(find.byType(SteepTimerCard), findsNothing);
      expect(find.byKey(const Key('shot-timer')), findsOneWidget);
    });

    testWidgets('with no steep time, uses the usual one for the tea type', (
      tester,
    ) async {
      await _pump(tester, form: true);

      expect(_display(tester), '2:00');
      expect(_note(tester), 'Steep 2:00 · usual for green tea');
    });

    testWidgets('a tea with no type gets 3:00', (tester) async {
      await _pump(tester, form: true, lastTeaId: 'tea-2');

      expect(_display(tester), '3:00');
      expect(_note(tester), 'Steep 3:00 · usual for tea');
    });

    testWidgets('follows the Steep field as it is typed', (tester) async {
      await _pump(tester, form: true);

      await tester.enterText(find.byKey(const Key('steep-field')), '90');
      await tester.pump();
      expect(_display(tester), '1:30');
      expect(_note(tester), 'Steep 1:30');

      await tester.enterText(find.byKey(const Key('steep-field')), '0');
      await tester.pump();
      expect(_note(tester), 'Steep 2:00 · usual for green tea');
    });

    testWidgets('a running countdown keeps the time it started with', (
      tester,
    ) async {
      await _pump(tester, form: true);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 10));

      await tester.enterText(find.byKey(const Key('steep-field')), '300');
      await tester.pump();

      expect(_display(tester), '1:50');
      await tester.tap(find.byKey(const Key('timer-stop-button')));
      await tester.pump();
    });

    testWidgets('stopping fills in the steep time', (tester) async {
      await _pump(tester, form: true);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 125, milliseconds: 600));
      await _tap(tester, 'timer-stop-button');

      expect(_field(tester, 'steep-field'), '125');
      expect(
        _note(tester),
        'Over by 0:05 · target 2:00',
        reason: 'the filled-in time does not move the target',
      );
    });

    testWidgets('a stop under a second leaves the field alone', (tester) async {
      await _pump(tester, form: true);
      await tester.enterText(find.byKey(const Key('steep-field')), '200');
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(milliseconds: 400));
      await _tap(tester, 'timer-stop-button');

      expect(_field(tester, 'steep-field'), '200');
    });

    testWidgets('the timed tea is saved with its steep time', (tester) async {
      await _pump(tester, form: true);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 95));
      await _tap(tester, 'timer-stop-button');

      await tester.enterText(find.byKey(const Key('dose-field')), '3');
      await tester.enterText(find.byKey(const Key('tea-water-field')), '200');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(_saved.single.teaId, 'tea-1');
      expect(_saved.single.details, const TeaDetails(waterG: 200, steepS: 95));
    });

    testWidgets('saving resets the timer for the next brew', (tester) async {
      await _pump(tester, form: true);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 95));
      await _tap(tester, 'timer-stop-button');
      await tester.enterText(find.byKey(const Key('dose-field')), '3');
      await tester.enterText(find.byKey(const Key('tea-water-field')), '200');

      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('timer-start-button')), findsOneWidget);
      expect(_field(tester, 'steep-field'), isEmpty);
    });

    testWidgets('the coffee timers and the steep timer are separate', (
      tester,
    ) async {
      await _pump(tester, form: true);
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 60));
      await _tap(tester, 'timer-stop-button');

      await tester.tap(find.byKey(const Key('method-espresso')));
      await tester.pumpAndSettle();
      expect(_display(tester), '0:00', reason: 'the shot timer is unused');

      await tester.tap(find.byKey(const Key('method-tea')));
      await tester.pumpAndSettle();
      expect(_display(tester), '1:00');
    });
  });
}
