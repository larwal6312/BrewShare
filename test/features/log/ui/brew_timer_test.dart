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
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_tea_repository.dart';
import '../data/shot_timer_test.dart' show FakeScreenAwake;
import '../data/steep_timer_test.dart' show FakeSteepAlert;

late DateTime _now;
late FakeSteepAlert _alert;
late List<Brew> _saved;

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _now = DateTime(2026, 12, 6, 9);
  _alert = FakeSteepAlert();
  _saved = [];
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        nowProvider.overrideWithValue(() => _now),
        idGeneratorProvider.overrideWithValue(() => 'new-id'),
        screenAwakeProvider.overrideWithValue(FakeScreenAwake()),
        steepAlertProvider.overrideWithValue(_alert),
        brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: BrewForm(
            submitLabel: 'Save brew',
            resetAfterSubmit: true,
            showTimer: true,
            onSubmit: (b) async => _saved.add(b),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, String method) async {
  await tester.tap(find.byKey(Key('method-$method')));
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

String _field(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

void main() {
  group('French press timer', () {
    testWidgets('shows 4:00 and says it is the usual time', (tester) async {
      await _pump(tester);
      await _pick(tester, 'frenchPress');

      expect(find.byType(SteepTimerCard), findsOneWidget);
      expect(_display(tester), '4:00');
      expect(_note(tester), 'Brew 4:00 · usual for French press');
    });

    testWidgets('follows the Steep time field as it is typed', (tester) async {
      await _pump(tester);
      await _pick(tester, 'frenchPress');

      await tester.enterText(find.byKey(const Key('total-time-field')), '210');
      await tester.pump();
      expect(_display(tester), '3:30');
      expect(_note(tester), 'Brew 3:30');

      await tester.enterText(find.byKey(const Key('total-time-field')), '');
      await tester.pump();
      expect(_display(tester), '4:00');
    });

    testWidgets('counts down, alerts at 0:00 and says Brewing', (tester) async {
      await _pump(tester);
      await _pick(tester, 'frenchPress');
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 30));

      expect(_display(tester), '3:30');
      expect(_note(tester), 'Brewing · 4:00');

      await _run(tester, const Duration(seconds: 210));
      expect(_note(tester), 'Ready');
      expect(_alert.rings, 1);
      await _tap(tester, 'timer-stop-button');
    });

    testWidgets('stopping fills in the steep time and it is saved', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'frenchPress');
      await tester.enterText(find.byKey(const Key('dose-field')), '30');
      await tester.enterText(find.byKey(const Key('water-field')), '500');
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 245, milliseconds: 300));
      await _tap(tester, 'timer-stop-button');

      expect(_field(tester, 'total-time-field'), '245');
      expect(_note(tester), 'Over by 0:05 · target 4:00');

      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();
      expect(
        _saved.single.details,
        const FrenchPressDetails(waterG: 500, steepS: 245),
      );
    });
  });

  group('AeroPress timer', () {
    testWidgets('shows 2:00 and says it is the usual time', (tester) async {
      await _pump(tester);
      await _pick(tester, 'aeroPress');

      expect(_display(tester), '2:00');
      expect(_note(tester), 'Brew 2:00 · usual for AeroPress');
    });

    testWidgets('stopping fills in the brew time', (tester) async {
      await _pump(tester);
      await _pick(tester, 'aeroPress');
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 95));
      await _tap(tester, 'timer-stop-button');

      expect(_field(tester, 'total-time-field'), '95');
      expect(_note(tester), 'Brewed · target 2:00');
    });
  });

  group('around the other timers', () {
    testWidgets('only French press and AeroPress get the brew timer', (
      tester,
    ) async {
      await _pump(tester);

      for (final method in ['espresso', 'pourOver', 'drip']) {
        await _pick(tester, method);
        expect(find.byType(SteepTimerCard), findsNothing, reason: method);
      }
      await _pick(tester, 'frenchPress');
      expect(find.byType(SteepTimerCard), findsOneWidget);
    });

    testWidgets('the tea steep timer and the brew timer are separate', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'frenchPress');
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 10));

      final container = ProviderScope.containerOf(
        tester.element(find.byType(BrewForm)),
      );
      expect(container.read(brewTimerProvider).isRunning, isTrue);
      expect(container.read(steepTimerProvider).isIdle, isTrue);
      await _tap(tester, 'timer-stop-button');
    });

    testWidgets('saving resets the brew timer for the next brew', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'aeroPress');
      await tester.enterText(find.byKey(const Key('dose-field')), '15');
      await tester.enterText(find.byKey(const Key('water-field')), '230');
      await _tap(tester, 'timer-start-button');
      await _run(tester, const Duration(seconds: 90));
      await _tap(tester, 'timer-stop-button');
      await tester.tap(find.byKey(const Key('save-button')));
      await tester.pumpAndSettle();

      expect(_display(tester), '2:00');
      expect(_field(tester, 'total-time-field'), '');
      expect(find.byKey(const Key('timer-start-button')), findsOneWidget);
    });
  });
}
