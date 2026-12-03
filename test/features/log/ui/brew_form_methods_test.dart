import 'package:brewshare/features/teas/data/tea_providers.dart';

import '../../../helpers/fake_tea_repository.dart';

import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/log/ui/brew_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';

final _now = DateTime(2026, 12, 2, 9);

const _espressoKeys = ['yield-field', 'time-field'];
const _pourOverKeys = [
  'water-field',
  'total-time-field',
  'bloom-water-field',
  'bloom-time-field',
  'pours-field',
];

final _pourOver = Brew(
  id: 'pour-1',
  brewedAt: DateTime(2026, 12, 1, 8),
  doseG: 15,
  details: const PourOverDetails(
    waterG: 250,
    bloomWaterG: 45,
    bloomS: 40,
    pours: 3,
    totalTimeS: 190,
  ),
  grindSetting: '24',
  waterTempC: 94,
  rating: 7.5,
  taste: Taste.balanced,
  notes: 'Bright',
);

late List<Brew> _submitted;

Future<void> _pump(
  WidgetTester tester, {
  Brew? initial,
  List<Brew> history = const [],
  bool resetAfterSubmit = false,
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
          FakeBeanRepository([const Bean(id: 'bean-1', name: 'Guji')]),
        ),
        brewRepositoryProvider.overrideWithValue(FakeBrewRepository(history)),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: BrewForm(
            initial: initial,
            submitLabel: 'Save brew',
            resetAfterSubmit: resetAfterSubmit,
            onSubmit: (b) async => _submitted.add(b),
          ),
        ),
      ),
    ),
  );
  // Let the brews load, so the form can pick its default method.
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

Future<void> _type(WidgetTester tester, String key, String text) =>
    tester.enterText(find.byKey(Key(key)), text);

Future<void> _pick(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(ChoiceChip, label));
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
  // Saving waits for the shots and bags to load, which takes a frame or two.
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

bool _methodSelected(WidgetTester tester, String name) =>
    tester.widget<ChoiceChip>(find.byKey(Key('method-$name'))).selected;

String? _ratio(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('ratio-text'))).data;

void _expectShown(List<String> keys, Matcher matcher) {
  for (final key in keys) {
    expect(find.byKey(Key(key)), matcher, reason: key);
  }
}

void main() {
  group('method chips', () {
    testWidgets('sit at the top with espresso chosen when nothing is logged', (
      tester,
    ) async {
      await _pump(tester);

      expect(find.byKey(const Key('method-selector')), findsOneWidget);
      expect(_methodSelected(tester, 'espresso'), isTrue);
      expect(_methodSelected(tester, 'pourOver'), isFalse);
      _expectShown(_espressoKeys, findsOneWidget);
      _expectShown(_pourOverKeys, findsNothing);
    });

    testWidgets('start on the method of the newest brew', (tester) async {
      await _pump(
        tester,
        history: [
          Brew(
            id: 'old-shot',
            brewedAt: DateTime(2026, 11, 30),
            doseG: 18,
            details: const EspressoDetails(yieldG: 36),
          ),
          _pourOver,
        ],
      );

      expect(_methodSelected(tester, 'pourOver'), isTrue);
      _expectShown(_pourOverKeys, findsOneWidget);
      _expectShown(_espressoKeys, findsNothing);
    });

    testWidgets('switching shows that method\'s fields', (tester) async {
      await _pump(tester);

      await _pick(tester, 'Pour-over');

      expect(_methodSelected(tester, 'pourOver'), isTrue);
      _expectShown(_pourOverKeys, findsOneWidget);
      _expectShown(_espressoKeys, findsNothing);

      await _pick(tester, 'Espresso');

      _expectShown(_espressoKeys, findsOneWidget);
      _expectShown(_pourOverKeys, findsNothing);
    });

    testWidgets('the shared fields are there for both methods', (tester) async {
      await _pump(tester, history: [_pourOver]);

      for (final key in [
        'dose-field',
        'temp-field',
        'grind-field',
        'notes-field',
        'bean-field',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.text('How did it taste?'), findsOneWidget);
      expect(find.text('Flavors'), findsOneWidget);
      expect(find.text('Rating'), findsOneWidget);
    });
  });

  group('switching mid-entry', () {
    testWidgets('keeps the shared fields', (tester) async {
      await _pump(tester);
      await _type(tester, 'dose-field', '15');
      await _type(tester, 'temp-field', '94');
      await _type(tester, 'grind-field', '24');
      await _type(tester, 'notes-field', 'Floral');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Sour'));
      await tester.pump();

      await _pick(tester, 'Pour-over');

      expect(_text(tester, 'dose-field'), '15');
      expect(_text(tester, 'temp-field'), '94');
      expect(_text(tester, 'grind-field'), '24');
      expect(_text(tester, 'notes-field'), 'Floral');
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Sour'))
            .selected,
        isTrue,
      );
    });

    testWidgets('remembers each method\'s own fields', (tester) async {
      await _pump(tester);
      await _type(tester, 'yield-field', '36');
      await _type(tester, 'time-field', '28');

      await _pick(tester, 'Pour-over');
      await _type(tester, 'water-field', '250');
      await _type(tester, 'pours-field', '3');

      await _pick(tester, 'Espresso');
      expect(_text(tester, 'yield-field'), '36');
      expect(_text(tester, 'time-field'), '28');

      await _pick(tester, 'Pour-over');
      expect(_text(tester, 'water-field'), '250');
      expect(_text(tester, 'pours-field'), '3');
    });
  });

  group('ratio', () {
    testWidgets('for pour-over is dose to water', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Pour-over');

      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '250');
      await tester.pump();

      expect(_ratio(tester), '1:16.7');
    });

    testWidgets('follows the method shown', (tester) async {
      await _pump(tester);
      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await tester.pump();
      expect(_ratio(tester), '1:2.0');

      await _pick(tester, 'Pour-over');
      expect(_ratio(tester), isEmpty, reason: 'no water yet');

      await _type(tester, 'water-field', '288');
      await tester.pump();
      expect(_ratio(tester), '1:16.0');
    });
  });

  group('saving a pour-over', () {
    testWidgets('stores every field', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Pour-over');

      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '250');
      await _type(tester, 'temp-field', '94');
      await _type(tester, 'grind-field', '24');
      await _type(tester, 'total-time-field', '190');
      await _type(tester, 'bloom-water-field', '45');
      await _type(tester, 'bloom-time-field', '40');
      await _type(tester, 'pours-field', '3');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Balanced'));
      await tester.tap(find.byKey(const Key('flavors-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('flavor-floral')));
      await _type(tester, 'notes-field', 'Bright');
      await _submit(tester);

      expect(_submitted, [
        Brew(
          id: 'new-id',
          brewedAt: _now,
          doseG: 15,
          details: const PourOverDetails(
            waterG: 250,
            bloomWaterG: 45,
            bloomS: 40,
            pours: 3,
            totalTimeS: 190,
          ),
          grindSetting: '24',
          waterTempC: 94,
          taste: Taste.balanced,
          notes: 'Bright',
          flavors: const [FlavorTag.floral],
        ),
      ]);
    });

    testWidgets('needs only dose and water', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Pour-over');

      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '250');
      await _submit(tester);

      expect(_submitted.single.details, const PourOverDetails(waterG: 250));
    });

    testWidgets('water is required', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Pour-over');

      await _type(tester, 'dose-field', '15');
      await _submit(tester);

      expect(_submitted, isEmpty);
      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('checks the pour-over fields', (tester) async {
      await _pump(tester);
      await _pick(tester, 'Pour-over');

      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '5000');
      await _type(tester, 'pours-field', '50');
      await _type(tester, 'bloom-time-field', '999');
      await _submit(tester);

      expect(_submitted, isEmpty);
      expect(find.text('Use 1-2000 g'), findsOneWidget);
      expect(find.text('Use 1-20'), findsOneWidget);
      expect(find.text('Use 1-300 s'), findsOneWidget);
    });

    testWidgets('does not check the hidden espresso fields', (tester) async {
      await _pump(tester);
      await _type(tester, 'yield-field', '9999');
      await _pick(tester, 'Pour-over');

      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '250');
      await _submit(tester);

      expect(_submitted.single.details, const PourOverDetails(waterG: 250));
    });

    testWidgets('leaves out what was typed for espresso', (tester) async {
      await _pump(tester);
      await _type(tester, 'yield-field', '36');
      await _type(tester, 'time-field', '28');
      await _pick(tester, 'Pour-over');

      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '250');
      await _submit(tester);

      expect(_submitted.single.espresso, isNull);
    });

    testWidgets('an espresso leaves out what was typed for pour-over', (
      tester,
    ) async {
      await _pump(tester);
      await _pick(tester, 'Pour-over');
      await _type(tester, 'water-field', '250');
      await _pick(tester, 'Espresso');

      await _type(tester, 'dose-field', '18');
      await _type(tester, 'yield-field', '36');
      await _submit(tester);

      expect(_submitted.single.details, const EspressoDetails(yieldG: 36));
    });

    testWidgets('clearing after saving stays on pour-over', (tester) async {
      await _pump(tester, resetAfterSubmit: true);
      await _pick(tester, 'Pour-over');

      await _type(tester, 'dose-field', '15');
      await _type(tester, 'water-field', '250');
      await _type(tester, 'pours-field', '3');
      await _submit(tester);

      expect(_methodSelected(tester, 'pourOver'), isTrue);
      expect(_text(tester, 'water-field'), isEmpty);
      expect(_text(tester, 'pours-field'), isEmpty);
    });
  });

  group('editing', () {
    testWidgets('a pour-over opens as pour-over with its values', (
      tester,
    ) async {
      await _pump(tester, initial: _pourOver);

      expect(_methodSelected(tester, 'pourOver'), isTrue);
      expect(_text(tester, 'dose-field'), '15');
      expect(_text(tester, 'water-field'), '250');
      expect(_text(tester, 'bloom-water-field'), '45');
      expect(_text(tester, 'bloom-time-field'), '40');
      expect(_text(tester, 'pours-field'), '3');
      expect(_text(tester, 'total-time-field'), '190');
      expect(_ratio(tester), '1:16.7');
    });

    testWidgets('an espresso opens as espresso even after pour-overs', (
      tester,
    ) async {
      final shot = Brew(
        id: 'shot',
        brewedAt: DateTime(2026, 11, 1),
        doseG: 18,
        details: const EspressoDetails(yieldG: 36),
      );
      await _pump(tester, initial: shot, history: [shot, _pourOver]);

      expect(_methodSelected(tester, 'espresso'), isTrue);
      expect(_text(tester, 'yield-field'), '36');
    });

    testWidgets('saving a pour-over unchanged hands back an equal brew', (
      tester,
    ) async {
      await _pump(tester, initial: _pourOver);

      await _submit(tester);

      expect(_submitted, [_pourOver]);
    });

    testWidgets('can change the method', (tester) async {
      await _pump(tester, initial: _pourOver);

      await _pick(tester, 'Espresso');
      await _type(tester, 'yield-field', '36');
      await _submit(tester);

      final saved = _submitted.single;
      expect(saved.id, 'pour-1');
      expect(saved.details, const EspressoDetails(yieldG: 36));
      expect(saved.doseG, 15, reason: 'shared fields carry over');
      expect(saved.notes, 'Bright');
    });
  });
}
