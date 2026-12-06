import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bag.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/bag_share.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/log/data/repeat_request.dart';
import 'package:brewshare/features/log/ui/brew_form.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_tea_repository.dart';
import '../../../helpers/method_picker.dart';

final _now = DateTime(2026, 12, 2, 9);

const _dripKeys = ['water-field', 'total-time-field', 'machine-field'];
const _bloomKeys = ['bloom-water-field', 'bloom-time-field', 'pours-field'];

final _drip = Brew(
  id: 'drip-1',
  brewedAt: DateTime(2026, 12, 1, 7),
  doseG: 30,
  details: const DripDetails(
    waterG: 500,
    brewTimeS: 330,
    machine: 'Moccamaster',
  ),
  grindSetting: 'medium',
  waterTempC: 93,
  rating: 8,
  taste: Taste.balanced,
  notes: 'Smooth',
);

/// A drip brew on another machine, newer than [_drip].
final _bonavita = Brew(
  id: 'drip-2',
  brewedAt: DateTime(2026, 12, 1, 9),
  doseG: 30,
  details: const DripDetails(waterG: 500, machine: 'Bonavita'),
);

late List<Brew> _submitted;
late ProviderContainer _container;

Future<void> _pump(
  WidgetTester tester, {
  Brew? initial,
  List<Brew> history = const [],
  bool resetAfterSubmit = false,
  bool acceptRepeat = false,
  List<Bag> bags = const [],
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
        beanRepositoryProvider.overrideWithValue(
          FakeBeanRepository([const Bean(id: 'bean-1', name: 'Guji')], bags),
        ),
        brewRepositoryProvider.overrideWithValue(FakeBrewRepository(history)),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: BrewForm(
            initial: initial,
            submitLabel: 'Save brew',
            resetAfterSubmit: resetAfterSubmit,
            acceptRepeat: acceptRepeat,
            onSubmit: (b) async => _submitted.add(b),
          ),
        ),
      ),
    ),
  );
  // Let the brews load, so the form can pick its default method.
  await tester.pumpAndSettle();
  _container = ProviderScope.containerOf(tester.element(find.byType(BrewForm)));
}

Future<void> _repeat(WidgetTester tester, Brew source) async {
  _container.read(repeatRequestProvider.notifier).request(source);
  await tester.pumpAndSettle();
}

String? _helper(WidgetTester tester, String key) => tester
    .widget<InputDecorator>(
      find
          .descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(InputDecorator),
          )
          .first,
    )
    .decoration
    .helperText;

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

Future<void> _type(WidgetTester tester, String key, String text) =>
    tester.enterText(find.byKey(Key(key)), text);

Future<void> _pick(WidgetTester tester, String label) =>
    pickMethodLabel(tester, label);

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
  // Saving waits for the shots and bags to load, which takes a frame or two.
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

bool _methodSelected(WidgetTester tester, String name) =>
    methodSelected(tester, name);

String? _ratio(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('ratio-text'))).data;

void _expectShown(List<String> keys, Matcher matcher) {
  for (final key in keys) {
    expect(find.byKey(Key(key)), matcher, reason: key);
  }
}

void main() {
  group('the drip chip', () {
    testWidgets('shows the drip fields, without bloom or pours', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      expect(_methodSelected(tester, 'drip'), isTrue);
      _expectShown(_dripKeys, findsOneWidget);
      _expectShown(_bloomKeys, findsNothing);
      _expectShown(['dose-field', 'temp-field', 'grind-field'], findsOneWidget);
      expect(find.byKey(const Key('yield-field')), findsNothing);
      expect(find.text('Brew time'), findsOneWidget);
      expect(find.text('Machine'), findsOneWidget);
    });

    testWidgets('the form starts on drip after a drip brew', (tester) async {
      await _pump(tester, history: [_drip]);

      expect(_methodSelected(tester, 'drip'), isTrue);
    });

    testWidgets('offers a bean, not a tea', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      expect(find.byKey(const Key('bean-field')), findsOneWidget);
      expect(find.byKey(const Key('tea-field')), findsNothing);
    });

    testWidgets('the ratio is dose to water', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await tester.pump();

      expect(_ratio(tester), '1:16.7');
    });
  });

  group('switching between pour-over and drip', () {
    testWidgets('keeps the water and the time', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Pour-over');
      await _type(tester, 'water-field', '300');
      await _type(tester, 'total-time-field', '200');

      await _pick(tester, 'Drip');

      expect(_text(tester, 'water-field'), '300');
      expect(_text(tester, 'total-time-field'), '200');
    });

    testWidgets('a drip brew leaves out the bloom and pours', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Pour-over');
      await _type(tester, 'bloom-water-field', '45');
      await _type(tester, 'pours-field', '3');
      await _pick(tester, 'Drip');

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _submit(tester);

      expect(_submitted.single.details, const DripDetails(waterG: 500));
    });

    testWidgets('a pour-over leaves out the machine', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');
      await _type(tester, 'machine-field', 'Moccamaster');
      await _pick(tester, 'Pour-over');

      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '250');
      await _submit(tester);

      expect(_submitted.single.details, const PourOverDetails(waterG: 250));
    });
  });

  group('saving a drip brew', () {
    testWidgets('stores every field', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _type(tester, 'temp-field', '93');
      await _type(tester, 'grind-field', 'medium');
      await _type(tester, 'total-time-field', '330');
      await _type(tester, 'machine-field', 'Moccamaster');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Balanced'));
      await _type(tester, 'notes-field', 'Smooth');
      await _submit(tester);

      expect(_submitted, [
        Brew(
          id: 'new-id',
          brewedAt: _now,
          doseG: 30,
          details: const DripDetails(
            waterG: 500,
            brewTimeS: 330,
            machine: 'Moccamaster',
          ),
          grindSetting: 'medium',
          waterTempC: 93,
          taste: Taste.balanced,
          notes: 'Smooth',
        ),
      ]);
    });

    testWidgets('needs only dose and water', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _submit(tester);

      expect(_submitted.single.details, const DripDetails(waterG: 500));
    });

    testWidgets('water is required', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      await _type(tester, 'dose-field', '30');
      await _submit(tester);

      expect(_submitted, isEmpty);
      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('checks the water and brew time', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '5000');
      await _type(tester, 'total-time-field', '9999');
      await _submit(tester);

      expect(_submitted, isEmpty);
      expect(find.text('Use 1-2000 g'), findsOneWidget);
      expect(find.text('Use 1-1800 s'), findsOneWidget);
    });

    testWidgets('trims the machine name', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _type(tester, 'machine-field', '  Moccamaster  ');
      await _submit(tester);

      expect(_submitted.single.drip!.machine, 'Moccamaster');
    });

    testWidgets('a blank machine is saved as none', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _type(tester, 'machine-field', '   ');
      await _submit(tester);

      expect(_submitted.single.drip!.machine, isNull);
    });

    testWidgets('the machine name stops at 40 characters', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      await _type(tester, 'machine-field', 'M' * 50);

      expect(_text(tester, 'machine-field'), 'M' * 40);
    });
  });

  group('beans and bags', () {
    testWidgets('a drip brew takes its dose from the bean\'s bag', (
      tester,
    ) async {
      await _pump(
        tester,
        bags: [
          Bag(
            id: 'bag-1',
            beanId: 'bean-1',
            addedAt: DateTime(2026, 11, 20),
            sizeG: 250,
          ),
        ],
      );
      await _pick(tester, 'Drip');
      await tester.tap(find.byKey(const Key('bean-field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guji').last);
      await tester.pumpAndSettle();

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _submit(tester);

      final saved = _submitted.single;
      expect(saved.beanId, 'bean-1');
      expect(saved.bagShares, const [BagShare(bagId: 'bag-1', grams: 30)]);
    });
  });

  group('the machine', () {
    testWidgets('is empty when no drip brew names one', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Drip');

      expect(_text(tester, 'machine-field'), isEmpty);
    });

    testWidgets('starts as the machine of the newest drip brew', (
      tester,
    ) async {
      await _pump(tester, history: [_drip, _bonavita]);

      expect(_text(tester, 'machine-field'), 'Bonavita');
    });

    testWidgets('is saved without touching it', (tester) async {
      await _pump(tester, history: [_drip]);

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _submit(tester);

      expect(_submitted.single.drip!.machine, 'Moccamaster');
    });

    testWidgets('can be changed', (tester) async {
      await _pump(tester, history: [_drip]);

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _type(tester, 'machine-field', 'Bonavita');
      await _submit(tester);

      expect(_submitted.single.drip!.machine, 'Bonavita');
    });

    testWidgets('can be cleared', (tester) async {
      await _pump(tester, history: [_drip]);

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _type(tester, 'machine-field', '');
      await _submit(tester);

      expect(_submitted.single.drip!.machine, isNull);
    });

    testWidgets('comes back after saving and clearing the form', (
      tester,
    ) async {
      await _pump(tester, history: [_drip], resetAfterSubmit: true);

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _type(tester, 'machine-field', '');
      await _submit(tester);

      expect(_methodSelected(tester, 'drip'), isTrue);
      expect(_text(tester, 'water-field'), isEmpty);
      expect(_text(tester, 'machine-field'), 'Moccamaster');
    });
  });

  group('editing', () {
    testWidgets('a drip brew opens as drip with its values', (tester) async {
      await _pump(tester, initial: _drip);

      expect(_methodSelected(tester, 'drip'), isTrue);
      expect(_text(tester, 'dose-field'), '30');
      expect(_text(tester, 'water-field'), '500');
      expect(_text(tester, 'total-time-field'), '330');
      expect(_text(tester, 'machine-field'), 'Moccamaster');
      expect(_text(tester, 'grind-field'), 'medium');
      expect(_ratio(tester), '1:16.7');
    });

    testWidgets('keeps its own machine, not the newest one', (tester) async {
      await _pump(tester, initial: _drip, history: [_drip, _bonavita]);

      expect(_text(tester, 'machine-field'), 'Moccamaster');
    });

    testWidgets('a drip brew without a machine stays without one', (
      tester,
    ) async {
      final bare = _drip.copyWith(details: const DripDetails(waterG: 500));
      await _pump(tester, initial: bare, history: [_drip, _bonavita]);

      expect(_text(tester, 'machine-field'), isEmpty);
      await _submit(tester);
      expect(_submitted.single.drip!.machine, isNull);
    });

    testWidgets('saving unchanged hands back an equal brew', (tester) async {
      await _pump(tester, initial: _drip);

      await _submit(tester);

      expect(_submitted, [_drip]);
    });

    testWidgets('can turn a drip brew into a pour-over', (tester) async {
      await _pump(tester, initial: _drip);

      await _pick(tester, 'Pour-over');
      await _submit(tester);

      final saved = _submitted.single;
      expect(saved.id, 'drip-1');
      expect(
        saved.details,
        const PourOverDetails(waterG: 500, totalTimeS: 330),
      );
      expect(saved.notes, 'Smooth');
    });
  });

  group('repeating a drip brew', () {
    testWidgets('fills in its values, but not how it tasted', (tester) async {
      await _pump(tester, acceptRepeat: true);
      await _pick(tester, 'Espresso');

      await _repeat(tester, _drip);

      expect(_methodSelected(tester, 'drip'), isTrue);
      expect(_text(tester, 'dose-field'), '30');
      expect(_text(tester, 'water-field'), '500');
      expect(_text(tester, 'total-time-field'), '330');
      expect(_text(tester, 'machine-field'), 'Moccamaster');
      expect(_text(tester, 'grind-field'), 'medium');
      expect(_text(tester, 'temp-field'), '93');
      expect(_text(tester, 'notes-field'), isEmpty);
      expect(_ratio(tester), '1:16.7');
      expect(find.byKey(const Key('repeat-banner')), findsOneWidget);
    });

    testWidgets('saves the same drip values, based on the brew', (
      tester,
    ) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, _drip);

      await _submit(tester);

      final saved = _submitted.single;
      expect(saved.details, _drip.details);
      expect(saved.basedOnBrewId, 'drip-1');
      expect(saved.taste, isNull);
      expect(saved.rating, isNull);
    });

    testWidgets('keeps its own machine, not the newest one', (tester) async {
      await _pump(tester, history: [_drip, _bonavita], acceptRepeat: true);
      expect(_text(tester, 'machine-field'), 'Bonavita');

      await _repeat(tester, _drip);

      expect(_text(tester, 'machine-field'), 'Moccamaster');
    });

    testWidgets('a brew without a machine leaves the field empty', (
      tester,
    ) async {
      await _pump(tester, history: [_drip], acceptRepeat: true);

      await _repeat(
        tester,
        _drip.copyWith(details: const DripDetails(waterG: 500)),
      );

      expect(_text(tester, 'machine-field'), isEmpty);
      expect(_text(tester, 'total-time-field'), isEmpty);
    });

    testWidgets('Start fresh brings back the last machine', (tester) async {
      await _pump(tester, history: [_bonavita], acceptRepeat: true);
      await _repeat(tester, _drip);

      await tester.tap(find.byKey(const Key('start-fresh-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('repeat-banner')), findsNothing);
      expect(_text(tester, 'water-field'), isEmpty);
      expect(_text(tester, 'machine-field'), 'Bonavita');
    });

    testWidgets('repeating a pour-over after a drip brew fills its water', (
      tester,
    ) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, _drip);

      await _repeat(
        tester,
        Brew(
          id: 'pour-1',
          brewedAt: DateTime(2026, 12, 1, 8),
          doseG: 15,
          details: const PourOverDetails(waterG: 250, totalTimeS: 190),
        ),
      );

      expect(_methodSelected(tester, 'pourOver'), isTrue);
      expect(_text(tester, 'water-field'), '250');
      expect(_text(tester, 'total-time-field'), '190');
      expect(find.textContaining('Was '), findsNothing);
    });
  });

  group('repeating a drip brew marks what changed', () {
    testWidgets('nothing is marked straight after repeating', (tester) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, _drip);

      expect(find.textContaining('Was '), findsNothing);
    });

    testWidgets('a changed water or brew time says what it was', (
      tester,
    ) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, _drip);

      await _type(tester, 'water-field', '600');
      await _type(tester, 'total-time-field', '');
      await tester.pump();

      expect(_helper(tester, 'water-field'), 'Was 500');
      expect(_helper(tester, 'total-time-field'), 'Was 330');
    });

    testWidgets('a changed machine says which it was', (tester) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, _drip);

      await _type(tester, 'machine-field', 'Bonavita');
      await tester.pump();

      expect(_helper(tester, 'machine-field'), 'Was Moccamaster');
    });

    testWidgets('a cleared machine says which it was', (tester) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, _drip);

      await _type(tester, 'machine-field', '');
      await tester.pump();

      expect(_helper(tester, 'machine-field'), 'Was Moccamaster');
    });

    testWidgets('a machine added to a brew without one says not set', (
      tester,
    ) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(
        tester,
        _drip.copyWith(details: const DripDetails(waterG: 500)),
      );

      await _type(tester, 'machine-field', 'Bonavita');
      await tester.pump();

      expect(_helper(tester, 'machine-field'), 'Was not set');
    });

    testWidgets('only spaces around the machine are not a change', (
      tester,
    ) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, _drip);

      await _type(tester, 'machine-field', ' Moccamaster ');
      await tester.pump();

      expect(_helper(tester, 'machine-field'), isNull);
    });

    testWidgets('changing back clears the mark', (tester) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, _drip);

      await _type(tester, 'machine-field', 'Bonavita');
      await tester.pump();
      expect(_helper(tester, 'machine-field'), 'Was Moccamaster');

      await _type(tester, 'machine-field', 'Moccamaster');
      await tester.pump();
      expect(_helper(tester, 'machine-field'), isNull);
    });
  });

  group('French press', () {
    final press = Brew(
      id: 'press-1',
      brewedAt: DateTime(2026, 12, 1, 7),
      doseG: 30,
      details: const FrenchPressDetails(waterG: 500, steepS: 240),
      grindSetting: 'coarse',
      waterTempC: 95,
      rating: 8,
    );

    testWidgets('shows dose, water, ratio, temp, grind and steep time', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'French press');

      _expectShown([
        'dose-field',
        'water-field',
        'temp-field',
        'grind-field',
        'total-time-field',
      ], findsOneWidget);
      _expectShown([
        ..._bloomKeys,
        'machine-field',
        'inverted-chip',
      ], findsNothing);
      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await tester.pump();
      expect(_ratio(tester), '1:16.7');
    });

    testWidgets('saves every field', (tester) async {
      await _pump(tester);
      await _pick(tester, 'French press');

      await _type(tester, 'dose-field', '30');
      await _type(tester, 'water-field', '500');
      await _type(tester, 'temp-field', '95');
      await _type(tester, 'grind-field', 'coarse');
      await _type(tester, 'total-time-field', '240');
      await _submit(tester);

      expect(_submitted, [
        Brew(
          id: 'new-id',
          brewedAt: _now,
          doseG: 30,
          details: const FrenchPressDetails(waterG: 500, steepS: 240),
          grindSetting: 'coarse',
          waterTempC: 95,
        ),
      ]);
    });

    testWidgets('needs water', (tester) async {
      await _pump(tester);
      await _pick(tester, 'French press');
      await _type(tester, 'dose-field', '30');
      await _submit(tester);

      expect(_submitted, isEmpty);
    });

    testWidgets('the form starts on French press after one', (tester) async {
      await _pump(tester, history: [press]);

      expect(_methodSelected(tester, 'frenchPress'), isTrue);
    });

    testWidgets('editing opens with its values and saves them unchanged', (
      tester,
    ) async {
      await _pump(tester, initial: press);

      expect(_text(tester, 'water-field'), '500');
      expect(_text(tester, 'total-time-field'), '240');
      await _submit(tester);
      expect(_submitted, [press]);
    });

    testWidgets('keeps the water and time when switching to drip', (
      tester,
    ) async {
      await _pump(tester, initial: press);
      await _pick(tester, 'Drip');

      expect(_text(tester, 'water-field'), '500');
      expect(_text(tester, 'total-time-field'), '240');
    });

    testWidgets('repeating fills it in and marks what changed', (tester) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, press);

      expect(_methodSelected(tester, 'frenchPress'), isTrue);
      expect(_text(tester, 'water-field'), '500');
      expect(_text(tester, 'total-time-field'), '240');
      expect(find.textContaining('Was '), findsNothing);

      await _type(tester, 'total-time-field', '270');
      await tester.pump();
      expect(_helper(tester, 'total-time-field'), 'Was 240');
    });

    testWidgets('a repeat saves the same values, based on the brew', (
      tester,
    ) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, press);
      await _submit(tester);

      expect(_submitted.single.details, press.details);
      expect(_submitted.single.basedOnBrewId, 'press-1');
    });
  });

  group('AeroPress', () {
    final aero = Brew(
      id: 'aero-1',
      brewedAt: DateTime(2026, 12, 1, 8),
      doseG: 15,
      details: const AeroPressDetails(
        waterG: 230,
        brewTimeS: 120,
        inverted: true,
      ),
      waterTempC: 85,
    );

    bool inverted(WidgetTester tester) => tester
        .widget<FilterChip>(find.byKey(const Key('inverted-chip')))
        .selected;

    testWidgets('shows the fields and an Inverted chip, off at first', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'AeroPress');

      _expectShown([
        'dose-field',
        'water-field',
        'total-time-field',
        'inverted-chip',
      ], findsOneWidget);
      _expectShown([..._bloomKeys, 'machine-field'], findsNothing);
      expect(inverted(tester), isFalse);
    });

    testWidgets('saves an upright brew', (tester) async {
      await _pump(tester);
      await _pick(tester, 'AeroPress');
      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '230');
      await _type(tester, 'total-time-field', '120');
      await _submit(tester);

      expect(
        _submitted.single.details,
        const AeroPressDetails(waterG: 230, brewTimeS: 120),
      );
    });

    testWidgets('saves an inverted brew', (tester) async {
      await _pump(tester);
      await _pick(tester, 'AeroPress');
      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '230');
      await tester.tap(find.byKey(const Key('inverted-chip')));
      await tester.pump();
      await _submit(tester);

      expect(
        _submitted.single.details,
        const AeroPressDetails(waterG: 230, inverted: true),
      );
    });

    testWidgets('editing opens inverted and saves unchanged', (tester) async {
      await _pump(tester, initial: aero);

      expect(inverted(tester), isTrue);
      await _submit(tester);
      expect(_submitted, [aero]);
    });

    testWidgets('repeating keeps inverted, and says when it changes', (
      tester,
    ) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, aero);

      expect(inverted(tester), isTrue);
      expect(find.byKey(const Key('inverted-was')), findsNothing);

      await tester.tap(find.byKey(const Key('inverted-chip')));
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(const Key('inverted-was'))).data,
        'Was Inverted',
      );
    });

    testWidgets('Inverted does not carry over to the next brew', (
      tester,
    ) async {
      await _pump(tester, initial: aero, resetAfterSubmit: true);
      await _submit(tester);

      expect(inverted(tester), isFalse);
    });
  });

  group('cold brew', () {
    final cold = Brew(
      id: 'cold-1',
      brewedAt: DateTime(2026, 12, 1, 7),
      doseG: 100,
      details: const ColdBrewDetails(
        waterG: 800,
        steepS: 57600,
        concentrate: true,
        dilutionG: 400,
      ),
      grindSetting: 'coarse',
    );

    bool concentrate(WidgetTester tester) => tester
        .widget<FilterChip>(find.byKey(const Key('concentrate-chip')))
        .selected;

    testWidgets('shows its fields, with no temperature or timer', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'Cold brew');

      _expectShown([
        'dose-field',
        'water-field',
        'grind-field',
        'steep-hours-field',
        'concentrate-chip',
      ], findsOneWidget);
      _expectShown([
        'temp-field',
        'total-time-field',
        'dilution-field',
        'machine-field',
        'inverted-chip',
        'steep-timer',
        ..._bloomKeys,
      ], findsNothing);
      expect(concentrate(tester), isFalse);
    });

    testWidgets('the ratio is dose to water', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Cold brew');
      await _type(tester, 'dose-field', '100');
      await _type(tester, 'water-field', '800');
      await tester.pump();

      expect(_ratio(tester), '1:8.0');
    });

    testWidgets('Concentrate shows the dilution field', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Cold brew');

      await tester.tap(find.byKey(const Key('concentrate-chip')));
      await tester.pump();
      expect(find.byKey(const Key('dilution-field')), findsOneWidget);

      await tester.tap(find.byKey(const Key('concentrate-chip')));
      await tester.pump();
      expect(find.byKey(const Key('dilution-field')), findsNothing);
    });

    testWidgets('saves a concentrate, with the steep in seconds', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'Cold brew');
      await _type(tester, 'dose-field', '100');
      await _type(tester, 'water-field', '800');
      await _type(tester, 'grind-field', 'coarse');
      await _type(tester, 'steep-hours-field', '16');
      await tester.tap(find.byKey(const Key('concentrate-chip')));
      await tester.pump();
      await _type(tester, 'dilution-field', '400');
      await _submit(tester);

      expect(_submitted, [
        Brew(
          id: 'new-id',
          brewedAt: _now,
          doseG: 100,
          details: const ColdBrewDetails(
            waterG: 800,
            steepS: 57600,
            concentrate: true,
            dilutionG: 400,
          ),
          grindSetting: 'coarse',
        ),
      ]);
    });

    testWidgets('a fractional steep is kept', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Cold brew');
      await _type(tester, 'dose-field', '100');
      await _type(tester, 'water-field', '800');
      await _type(tester, 'steep-hours-field', '18.5');
      await _submit(tester);

      expect(_submitted.single.coldBrew?.steepS, 66600);
    });

    testWidgets('a dilution is dropped once it is not a concentrate', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'Cold brew');
      await _type(tester, 'dose-field', '100');
      await _type(tester, 'water-field', '800');
      await tester.tap(find.byKey(const Key('concentrate-chip')));
      await tester.pump();
      await _type(tester, 'dilution-field', '400');
      await tester.tap(find.byKey(const Key('concentrate-chip')));
      await tester.pump();
      await _submit(tester);

      expect(_submitted.single.details, const ColdBrewDetails(waterG: 800));
    });

    testWidgets('needs only dose and water', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Cold brew');
      await _type(tester, 'dose-field', '100');
      await _type(tester, 'water-field', '800');
      await _submit(tester);

      expect(_submitted.single.details, const ColdBrewDetails(waterG: 800));
    });

    testWidgets('checks the steep time', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Cold brew');
      await _type(tester, 'dose-field', '100');
      await _type(tester, 'water-field', '800');
      await _type(tester, 'steep-hours-field', '100');
      await _submit(tester);

      expect(_submitted, isEmpty);
      expect(find.text('Use 0.5-72 h'), findsOneWidget);
    });

    testWidgets('does not save a temperature typed for another method', (
      tester,
    ) async {
      await _pump(tester);
      await _type(tester, 'temp-field', '93');
      await _pick(tester, 'Cold brew');
      await _type(tester, 'dose-field', '100');
      await _type(tester, 'water-field', '800');
      await _submit(tester);

      expect(_submitted.single.waterTempC, isNull);
    });

    testWidgets('the form starts on cold brew after one', (tester) async {
      await _pump(tester, history: [cold]);

      expect(_methodSelected(tester, 'coldBrew'), isTrue);
    });

    testWidgets('editing opens with its values and saves them unchanged', (
      tester,
    ) async {
      await _pump(tester, initial: cold);

      expect(_text(tester, 'water-field'), '800');
      expect(_text(tester, 'steep-hours-field'), '16');
      expect(_text(tester, 'dilution-field'), '400');
      expect(concentrate(tester), isTrue);
      await _submit(tester);
      expect(_submitted, [cold]);
    });

    testWidgets('repeating fills it in and marks what changed', (tester) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, cold);

      expect(_text(tester, 'water-field'), '800');
      expect(_text(tester, 'steep-hours-field'), '16');
      expect(concentrate(tester), isTrue);
      expect(find.textContaining('Was '), findsNothing);

      await _type(tester, 'steep-hours-field', '12');
      await _type(tester, 'dilution-field', '300');
      await tester.tap(find.byKey(const Key('concentrate-chip')));
      await tester.pump();

      expect(_helper(tester, 'steep-hours-field'), 'Was 16 h');
      expect(
        tester.widget<Text>(find.byKey(const Key('concentrate-was'))).data,
        'Was Concentrate',
      );
    });

    testWidgets('a repeat saves the same values, based on the brew', (
      tester,
    ) async {
      await _pump(tester, acceptRepeat: true);
      await _repeat(tester, cold);
      await _submit(tester);

      expect(_submitted.single.details, cold.details);
      expect(_submitted.single.basedOnBrewId, 'cold-1');
    });

    testWidgets('Concentrate does not carry over to the next brew', (
      tester,
    ) async {
      await _pump(tester, initial: cold, resetAfterSubmit: true);
      await _submit(tester);

      expect(concentrate(tester), isFalse);
      expect(_text(tester, 'steep-hours-field'), '');
    });
  });
}
