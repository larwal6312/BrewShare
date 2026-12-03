import 'package:brewshare/features/teas/data/tea_providers.dart';

import '../../../helpers/fake_tea_repository.dart';

import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/brews/data/brew_providers.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:brewshare/features/log/data/repeat_request.dart';
import 'package:brewshare/features/log/ui/brew_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_bean_repository.dart';
import '../../../helpers/fake_brew_repository.dart';

late List<Brew> _submitted;

Future<void> _pump(
  WidgetTester tester, {
  Brew? initial,
  bool repeat = false,
}) async {
  tester.view.physicalSize = const Size(1000, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _submitted = [];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        nowProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9)),
        idGeneratorProvider.overrideWithValue(() => 'new-id'),
        teaRepositoryProvider.overrideWithValue(FakeTeaRepository()),
        beanRepositoryProvider.overrideWithValue(FakeBeanRepository()),
        brewRepositoryProvider.overrideWithValue(FakeBrewRepository()),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: BrewForm(
            initial: initial,
            submitLabel: 'Save',
            resetAfterSubmit: initial == null,
            acceptRepeat: repeat,
            onSubmit: (b) async => _submitted.add(b),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _fillAndSave(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('dose-field')), '18');
  await tester.enterText(find.byKey(const Key('yield-field')), '36');
  await tester.ensureVisible(find.byKey(const Key('save-button')));
  await tester.tap(find.byKey(const Key('save-button')));
  await tester.pumpAndSettle();
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

Future<void> _pick(WidgetTester tester, FlavorTag tag) async {
  final chip = find.byKey(Key('flavor-${tag.name}'));
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await tester.pump();
}

Future<void> _openFlavors(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('flavors-tile')));
  await tester.tap(find.byKey(const Key('flavors-tile')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new shot with no tags saves an empty list', (tester) async {
    await _pump(tester);

    await _fillAndSave(tester);

    expect(_submitted.single.flavors, isEmpty);
  });

  testWidgets('chosen tags are saved, in list order', (tester) async {
    await _pump(tester);
    await _openFlavors(tester);
    await _pick(tester, FlavorTag.honey);
    await _pick(tester, FlavorTag.citrus);

    await _fillAndSave(tester);

    expect(_submitted.single.flavors, [FlavorTag.citrus, FlavorTag.honey]);
  });

  testWidgets('a tag tapped twice is not saved', (tester) async {
    await _pump(tester);
    await _openFlavors(tester);
    await _pick(tester, FlavorTag.honey);
    await _pick(tester, FlavorTag.honey);

    await _fillAndSave(tester);

    expect(_submitted.single.flavors, isEmpty);
  });

  testWidgets('the form clears the tags after saving', (tester) async {
    await _pump(tester);
    await _openFlavors(tester);
    await _pick(tester, FlavorTag.honey);
    await _fillAndSave(tester);

    expect(find.byKey(const Key('flavors-summary')), findsOneWidget);
    expect(find.text('Optional'), findsOneWidget);
    await _fillAndSave(tester);
    expect(_submitted.last.flavors, isEmpty);
  });

  testWidgets('editing starts with the saved tags chosen', (tester) async {
    await _pump(
      tester,
      initial: Brew(
        id: 'a',
        brewedAt: DateTime(2026, 11, 20),
        doseG: 18,
        details: EspressoDetails(yieldG: 36),
        flavors: const [FlavorTag.berry, FlavorTag.vanilla],
      ),
    );

    expect(find.text('Berry, Vanilla'), findsOneWidget);
    expect(
      tester.widget<FilterChip>(find.byKey(const Key('flavor-berry'))).selected,
      isTrue,
    );
  });

  testWidgets('editing can add and remove tags', (tester) async {
    await _pump(
      tester,
      initial: Brew(
        id: 'a',
        brewedAt: DateTime(2026, 11, 20),
        doseG: 18,
        details: EspressoDetails(yieldG: 36),
        flavors: const [FlavorTag.berry],
      ),
    );
    await _pick(tester, FlavorTag.berry);
    await _pick(tester, FlavorTag.caramel);

    await tester.ensureVisible(find.byKey(const Key('save-button')));
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(_submitted.single.flavors, [FlavorTag.caramel]);
  });

  testWidgets('repeating a shot starts with no tags', (tester) async {
    await _pump(tester, repeat: true);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BrewForm)),
    );

    container
        .read(repeatRequestProvider.notifier)
        .request(
          Brew(
            id: 'src',
            brewedAt: DateTime(2026, 11, 20),
            doseG: 18,
            details: EspressoDetails(yieldG: 36),
            flavors: const [FlavorTag.citrus, FlavorTag.honey],
          ),
        );
    await tester.pumpAndSettle();

    expect(find.text('Optional'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('save-button')));
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(_submitted.single.flavors, isEmpty);
    expect(_submitted.single.basedOnBrewId, 'src');
  });

  testWidgets('tags picked before a repeat are cleared by it', (tester) async {
    await _pump(tester, repeat: true);
    await _openFlavors(tester);
    await _pick(tester, FlavorTag.honey);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BrewForm)),
    );

    container
        .read(repeatRequestProvider.notifier)
        .request(
          Brew(
            id: 'src',
            brewedAt: DateTime(2026, 11, 20),
            doseG: 18,
            details: EspressoDetails(yieldG: 36),
          ),
        );
    await tester.pumpAndSettle();

    expect(find.text('Optional'), findsOneWidget);
  });
}
