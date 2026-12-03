import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/log/data/repeat_request.dart';
import 'package:brewshare/features/log/ui/brew_form.dart';
import 'package:brewshare/features/log/ui/pour_over_timer_card.dart';
import 'package:brewshare/features/log/ui/shot_timer_card.dart';
import 'package:brewshare/features/log/ui/steep_timer_card.dart';
import 'package:brewshare/features/teas/data/tea_providers.dart';
import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';
import '../../../helpers/fake_tea_repository.dart';

final _now = DateTime(2026, 12, 3, 16);

const _dhp = Tea(id: 'tea-1', name: 'Da Hong Pao', type: TeaType.oolong);
const _sencha = Tea(id: 'tea-2', name: 'Sencha', type: TeaType.green);

const _teaKeys = [
  'tea-field',
  'tea-water-field',
  'steep-field',
  'vessel-field',
  'addition-milk',
];
const _coffeeKeys = [
  'bean-field',
  'grind-field',
  'yield-field',
  'time-field',
  'water-field',
];

final _teaBrew = Brew(
  id: 'tea-brew',
  brewedAt: DateTime(2026, 12, 2, 15),
  doseG: 2.5,
  details: const TeaDetails(
    waterG: 250,
    steepS: 180,
    vessel: Vessel.teapot,
    additions: [TeaAddition.milk, TeaAddition.honey],
  ),
  waterTempC: 95,
  rating: 8,
  taste: Taste.strong,
  notes: 'Malty',
  teaId: 'tea-1',
  flavors: const [FlavorTag.honey, FlavorTag.malty],
);

final _espresso = Brew(
  id: 'shot',
  brewedAt: DateTime(2026, 12, 1, 8),
  doseG: 18,
  details: EspressoDetails(yieldG: 36),
  beanId: 'bean-1',
);

late List<Brew> _submitted;
late ProviderContainer _container;

Future<void> _pump(
  WidgetTester tester, {
  Brew? initial,
  List<Brew> history = const [],
  List<Tea> teas = const [_dhp, _sencha],
  bool resetAfterSubmit = false,
  bool showTimer = false,
  bool acceptRepeat = false,
}) async {
  tester.view.physicalSize = const Size(1000, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  _submitted = [];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        nowProvider.overrideWithValue(() => _now),
        idGeneratorProvider.overrideWithValue(() => 'new-id'),
        beanRepositoryProvider.overrideWithValue(
          FakeBeanRepository([const Bean(id: 'bean-1', name: 'Guji')]),
        ),
        brewRepositoryProvider.overrideWithValue(FakeBrewRepository(history)),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository(teas)),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: BrewForm(
            initial: initial,
            submitLabel: 'Save brew',
            resetAfterSubmit: resetAfterSubmit,
            showTimer: showTimer,
            acceptRepeat: acceptRepeat,
            onSubmit: (b) async => _submitted.add(b),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  _container = ProviderScope.containerOf(tester.element(find.byType(BrewForm)));
}

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

Future<void> _type(WidgetTester tester, String key, String text) =>
    tester.enterText(find.byKey(Key(key)), text);

Future<void> _method(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(Key('method-$name')));
  await tester.pumpAndSettle();
}

Future<void> _chooseFrom(WidgetTester tester, String key, String item) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

String? _ratio(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('ratio-text'))).data;

void _expectShown(List<String> keys, Matcher matcher) {
  for (final key in keys) {
    expect(find.byKey(Key(key)), matcher, reason: key);
  }
}

T? _dropdownValue<T>(WidgetTester tester, String key) =>
    tester.widget<DropdownButton<T?>>(find.byKey(Key(key))).value;

bool _chip(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  group('the tea fields', () {
    testWidgets('picking Tea shows the tea fields instead of coffee ones', (
      tester,
    ) async {
      await _pump(tester);

      await _method(tester, 'tea');

      _expectShown(_teaKeys, findsOneWidget);
      _expectShown(_coffeeKeys, findsNothing);
      expect(find.text('Leaf'), findsOneWidget);
      expect(find.text('ml'), findsOneWidget);
      expect(find.text('Steep'), findsOneWidget);
      expect(find.text('Added'), findsOneWidget);
      for (final a in TeaAddition.values) {
        expect(find.widgetWithText(FilterChip, a.label), findsOneWidget);
      }
    });

    testWidgets('shows the tea tastes', (tester) async {
      await _pump(tester);
      await _method(tester, 'tea');

      for (final t in Taste.forDrink(DrinkKind.tea)) {
        expect(find.widgetWithText(ChoiceChip, t.label), findsOneWidget);
      }
      expect(find.widgetWithText(ChoiceChip, 'Sour'), findsNothing);
    });

    testWidgets('the ratio is leaf to water', (tester) async {
      await _pump(tester);
      await _method(tester, 'tea');

      await _type(tester, 'dose-field', '2.5');
      await _type(tester, 'tea-water-field', '250');
      await tester.pump();

      expect(_ratio(tester), '1:100.0');
    });

    testWidgets('lists the teas to pick from, with None', (tester) async {
      await _pump(tester);
      await _method(tester, 'tea');

      await tester.tap(find.byKey(const Key('tea-field')));
      await tester.pumpAndSettle();

      expect(find.text('Da Hong Pao'), findsWidgets);
      expect(find.text('Sencha'), findsWidgets);
      expect(find.text('None'), findsWidgets);
    });

    testWidgets('with no teas, says where to add one', (tester) async {
      await _pump(tester, teas: const []);
      await _method(tester, 'tea');

      expect(find.byKey(const Key('tea-field')), findsNothing);
      expect(find.text('No teas yet. Add one in the Pantry tab.'), findsOne);
    });

    // Changed in tea step 9: tea has its own timer now.
    testWidgets('shows the steep timer, not a coffee timer, for tea', (
      tester,
    ) async {
      await _pump(tester, showTimer: true);
      expect(find.byType(ShotTimerCard), findsOneWidget);

      await _method(tester, 'tea');

      expect(find.byType(ShotTimerCard), findsNothing);
      expect(find.byType(PourOverTimerCard), findsNothing);
      expect(find.byType(SteepTimerCard), findsOneWidget);
    });
  });

  group('logging a tea', () {
    testWidgets('saves every tea value', (tester) async {
      await _pump(tester);
      await _method(tester, 'tea');

      await _chooseFrom(tester, 'tea-field', 'Sencha');
      await _type(tester, 'dose-field', '3');
      await _type(tester, 'tea-water-field', '200');
      await _type(tester, 'temp-field', '70');
      await _type(tester, 'steep-field', '90');
      await _chooseFrom(tester, 'vessel-field', 'Infuser');
      // Picked out of order: saved in list order.
      await tester.tap(find.widgetWithText(FilterChip, 'Lemon'));
      await tester.tap(find.widgetWithText(FilterChip, 'Honey'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Astringent'));
      await tester.pump();
      await _submit(tester);

      final brew = _submitted.single;
      expect(brew.method.name, 'tea');
      expect(brew.doseG, 3);
      expect(
        brew.details,
        const TeaDetails(
          waterG: 200,
          steepS: 90,
          vessel: Vessel.infuser,
          additions: [TeaAddition.honey, TeaAddition.lemon],
        ),
      );
      expect(brew.waterTempC, 70);
      expect(brew.teaId, 'tea-2');
      expect(brew.taste, Taste.astringent);
      expect(brew.beanId, isNull);
      expect(brew.bagShares, isEmpty);
      expect(brew.grindSetting, isNull);
    });

    testWidgets('needs only leaf and water', (tester) async {
      await _pump(tester);
      await _method(tester, 'tea');

      await _type(tester, 'dose-field', '2');
      await _type(tester, 'tea-water-field', '300');
      await _submit(tester);

      expect(_submitted.single.details, const TeaDetails(waterG: 300));
      expect(_submitted.single.teaId, isNull);
    });

    testWidgets('tapping an addition twice removes it', (tester) async {
      await _pump(tester);
      await _method(tester, 'tea');

      await _type(tester, 'dose-field', '2');
      await _type(tester, 'tea-water-field', '300');
      await tester.tap(find.widgetWithText(FilterChip, 'Milk'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilterChip, 'Milk'));
      await tester.pump();
      await _submit(tester);

      expect(_submitted.single.tea!.additions, isEmpty);
    });

    testWidgets('a bean and grind typed for coffee are not saved on a tea', (
      tester,
    ) async {
      await _pump(tester);
      await _chooseFrom(tester, 'bean-field', 'Guji');
      await _type(tester, 'grind-field', '12');

      await _method(tester, 'tea');
      await _type(tester, 'dose-field', '2');
      await _type(tester, 'tea-water-field', '300');
      await _submit(tester);

      expect(_submitted.single.beanId, isNull);
      expect(_submitted.single.grindSetting, isNull);
    });

    testWidgets('a tea picked, then switching to espresso, saves no tea', (
      tester,
    ) async {
      await _pump(tester);
      await _method(tester, 'tea');
      await _chooseFrom(tester, 'tea-field', 'Sencha');

      await _method(tester, 'espresso');
      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _submit(tester);

      expect(_submitted.single.teaId, isNull);
      expect(_submitted.single.espresso, isNotNull);
    });

    testWidgets('clears the tea values after saving when asked to', (
      tester,
    ) async {
      await _pump(tester, resetAfterSubmit: true, teas: const [_sencha]);
      await _method(tester, 'tea');
      await _chooseFrom(tester, 'tea-field', 'Sencha');
      await _type(tester, 'dose-field', '2');
      await _type(tester, 'tea-water-field', '300');
      await _type(tester, 'steep-field', '120');
      await _chooseFrom(tester, 'vessel-field', 'Mug');
      await tester.tap(find.widgetWithText(FilterChip, 'Sugar'));
      await tester.pump();
      await _submit(tester);

      expect(_text(tester, 'tea-water-field'), '');
      expect(_text(tester, 'steep-field'), '');
      expect(_dropdownValue<Vessel>(tester, 'vessel-field'), isNull);
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'Sugar'))
            .selected,
        isFalse,
      );
    });
  });

  group('checks the tea input', () {
    testWidgets('leaf and water are required', (tester) async {
      await _pump(tester);
      await _method(tester, 'tea');

      await _submit(tester);

      expect(find.text('Required'), findsNWidgets(2));
      expect(_submitted, isEmpty);
    });

    testWidgets('leaf must be 0.5-50 g', (tester) async {
      await _pump(tester);
      await _method(tester, 'tea');

      await _type(tester, 'dose-field', '0.4');
      await _type(tester, 'tea-water-field', '250');
      await _submit(tester);
      expect(find.text('Use 0.5-50 g'), findsOneWidget);

      await _type(tester, 'dose-field', '0.5');
      await _submit(tester);
      expect(_submitted.single.doseG, 0.5);
    });

    testWidgets('water, temperature and steep time have their own ranges', (
      tester,
    ) async {
      await _pump(tester);
      await _method(tester, 'tea');

      await _type(tester, 'dose-field', '2');
      await _type(tester, 'tea-water-field', '19');
      await _type(tester, 'temp-field', '39');
      await _type(tester, 'steep-field', '1801');
      await _submit(tester);

      expect(find.text('Use 20-2000 ml'), findsOneWidget);
      expect(find.text('Use 40-100'), findsOneWidget);
      expect(find.text('Use 1-1800 s'), findsOneWidget);
      expect(_submitted, isEmpty);
    });

    testWidgets('accepts green tea water cooler than coffee allows', (
      tester,
    ) async {
      await _pump(tester);
      await _method(tester, 'tea');

      await _type(tester, 'dose-field', '3');
      await _type(tester, 'tea-water-field', '150');
      await _type(tester, 'temp-field', '45');
      await _submit(tester);

      expect(_submitted.single.waterTempC, 45);
    });
  });

  group('switching between coffee and tea', () {
    testWidgets('keeps the dose and temperature', (tester) async {
      await _pump(tester);
      await _type(tester, 'dose-field', '18');
      await _type(tester, 'temp-field', '93');

      await _method(tester, 'tea');

      expect(_text(tester, 'dose-field'), '18');
      expect(_text(tester, 'temp-field'), '93');
    });

    testWidgets('keeps the tea values while coffee is shown', (tester) async {
      await _pump(tester);
      await _method(tester, 'tea');
      await _type(tester, 'tea-water-field', '250');
      await _type(tester, 'steep-field', '180');

      await _method(tester, 'pourOver');
      await _method(tester, 'tea');

      expect(_text(tester, 'tea-water-field'), '250');
      expect(_text(tester, 'steep-field'), '180');
    });

    testWidgets('a coffee taste is not saved on a tea, but comes back', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Sour'));
      await tester.pump();

      await _method(tester, 'tea');
      await _type(tester, 'dose-field', '2');
      await _type(tester, 'tea-water-field', '250');
      await _submit(tester);
      expect(_submitted.single.taste, isNull);

      await _method(tester, 'espresso');
      expect(_chip(tester, 'Sour'), isTrue);
    });

    testWidgets('a shared taste carries over', (tester) async {
      await _pump(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Balanced'));
      await tester.pump();

      await _method(tester, 'tea');
      await _type(tester, 'dose-field', '2');
      await _type(tester, 'tea-water-field', '250');
      await _submit(tester);

      expect(_submitted.single.taste, Taste.balanced);
    });

    testWidgets('keeps only the flavors tea offers, and coffee ones aside', (
      tester,
    ) async {
      await _pump(tester);
      await tester.tap(find.byKey(const Key('flavors-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('flavor-chocolate')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('flavor-honey')));
      await tester.pump();

      await _method(tester, 'tea');
      // Only honey shows as picked: chocolate isn't a tea flavor.
      expect(find.text('Honey'), findsWidgets);
      expect(find.text('Chocolate, Honey'), findsNothing);
      await tester.tap(find.byKey(const Key('flavor-grassy')));
      await tester.pump();
      await _type(tester, 'dose-field', '2');
      await _type(tester, 'tea-water-field', '250');
      await _submit(tester);
      expect(_submitted.single.flavors, [FlavorTag.honey, FlavorTag.grassy]);

      // Chocolate is still picked when coffee comes back.
      await _method(tester, 'espresso');
      expect(
        tester
            .widget<FilterChip>(find.byKey(const Key('flavor-chocolate')))
            .selected,
        isTrue,
      );
    });
  });

  group('starting values', () {
    testWidgets('starts on tea, with the last tea, after a tea', (
      tester,
    ) async {
      await _pump(tester, history: [_espresso, _teaBrew]);

      expect(
        tester.widget<ChoiceChip>(find.byKey(const Key('method-tea'))).selected,
        isTrue,
      );
      expect(_dropdownValue<String>(tester, 'tea-field'), 'tea-1');
    });

    testWidgets('the last tea is picked even after a coffee', (tester) async {
      await _pump(
        tester,
        history: [
          _teaBrew,
          _espresso.copyWith(brewedAt: DateTime(2026, 12, 3)),
        ],
      );

      await _method(tester, 'tea');

      expect(_dropdownValue<String>(tester, 'tea-field'), 'tea-1');
    });

    testWidgets('editing a tea fills in every value', (tester) async {
      await _pump(tester, initial: _teaBrew);

      expect(_text(tester, 'dose-field'), '2.5');
      expect(_text(tester, 'tea-water-field'), '250');
      expect(_text(tester, 'temp-field'), '95');
      expect(_text(tester, 'steep-field'), '180');
      expect(_dropdownValue<Vessel>(tester, 'vessel-field'), Vessel.teapot);
      expect(_dropdownValue<String>(tester, 'tea-field'), 'tea-1');
      expect(_chip(tester, 'Strong'), isTrue);
      expect(
        tester
            .widget<FilterChip>(find.widgetWithText(FilterChip, 'Milk'))
            .selected,
        isTrue,
      );
    });

    testWidgets('saving an unchanged tea gives back the same brew', (
      tester,
    ) async {
      await _pump(tester, initial: _teaBrew);

      await _submit(tester);

      expect(_submitted.single, _teaBrew);
    });

    testWidgets('editing a tea whose tea was deleted keeps the link', (
      tester,
    ) async {
      await _pump(tester, initial: _teaBrew, teas: const [_sencha]);

      expect(_dropdownValue<String>(tester, 'tea-field'), isNull);
      await _submit(tester);

      expect(_submitted.single.teaId, 'tea-1');
    });

    testWidgets('repeating a tea fills in the tea values', (tester) async {
      await _pump(tester, acceptRepeat: true);

      _container.read(repeatRequestProvider.notifier).request(_teaBrew);
      await tester.pumpAndSettle();

      expect(
        tester.widget<ChoiceChip>(find.byKey(const Key('method-tea'))).selected,
        isTrue,
      );
      expect(_text(tester, 'dose-field'), '2.5');
      expect(_text(tester, 'tea-water-field'), '250');
      expect(_text(tester, 'steep-field'), '180');
      expect(_dropdownValue<Vessel>(tester, 'vessel-field'), Vessel.teapot);
      expect(_dropdownValue<String>(tester, 'tea-field'), 'tea-1');

      await _submit(tester);
      expect(_submitted.single.tea, _teaBrew.tea);
      expect(_submitted.single.teaId, 'tea-1');
      expect(_submitted.single.basedOnBrewId, 'tea-brew');
    });
  });

  group('repeating a tea marks what changed', () {
    Future<void> repeat(WidgetTester tester) async {
      await _pump(tester, acceptRepeat: true);
      _container.read(repeatRequestProvider.notifier).request(_teaBrew);
      await tester.pumpAndSettle();
    }

    String? helper(WidgetTester tester, String key) => tester
        .widget<InputDecorator>(
          find
              .ancestor(
                of: find.byKey(Key(key)),
                matching: find.byType(InputDecorator),
              )
              .first,
        )
        .decoration
        .helperText;

    testWidgets('nothing is marked straight after repeating', (tester) async {
      await repeat(tester);

      expect(find.textContaining('Was '), findsNothing);
    });

    testWidgets('a changed water or steep time says what it was', (
      tester,
    ) async {
      await repeat(tester);

      await _type(tester, 'tea-water-field', '300');
      await _type(tester, 'steep-field', '');
      await tester.pump();

      expect(find.text('Was 250'), findsOneWidget);
      expect(find.text('Was 180'), findsOneWidget);
    });

    testWidgets('changing back clears the mark', (tester) async {
      await repeat(tester);

      await _type(tester, 'steep-field', '200');
      await tester.pump();
      expect(find.text('Was 180'), findsOneWidget);

      await _type(tester, 'steep-field', '180');
      await tester.pump();
      expect(find.text('Was 180'), findsNothing);
    });

    testWidgets('a changed vessel says what it was', (tester) async {
      await repeat(tester);

      await _chooseFrom(tester, 'vessel-field', 'Mug');

      expect(helper(tester, 'vessel-field'), 'Was Teapot');
    });

    testWidgets('a changed tea says which it was', (tester) async {
      await repeat(tester);

      await _chooseFrom(tester, 'tea-field', 'Sencha');

      expect(helper(tester, 'tea-field'), 'Was Da Hong Pao');
    });

    testWidgets('changed additions say what they were', (tester) async {
      await repeat(tester);

      await tester.tap(find.byKey(const Key('addition-milk')));
      await tester.pump();

      expect(
        tester.widget<Text>(find.byKey(const Key('additions-was'))).data,
        'Was Milk, honey',
      );

      await tester.tap(find.byKey(const Key('addition-milk')));
      await tester.pump();
      expect(find.byKey(const Key('additions-was')), findsNothing);
    });

    testWidgets('a repeat with nothing added says so once one is picked', (
      tester,
    ) async {
      await _pump(tester, acceptRepeat: true);
      _container
          .read(repeatRequestProvider.notifier)
          .request(_teaBrew.copyWith(details: const TeaDetails(waterG: 250)));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('addition-lemon')));
      await tester.pump();

      expect(
        tester.widget<Text>(find.byKey(const Key('additions-was'))).data,
        'Was nothing',
      );
    });
  });
}
