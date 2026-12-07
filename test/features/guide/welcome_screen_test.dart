import 'package:brewshare/features/guide/ui/welcome_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

late List<bool> _finished;

Future<void> _pump(WidgetTester tester) {
  _finished = [];
  return tester.pumpWidget(
    MaterialApp(
      home: WelcomeScreen(
        onFinish: ({required bool openPantry}) => _finished.add(openPantry),
      ),
    ),
  );
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('welcome-next')));
  await tester.pumpAndSettle();
}

void main() {
  test('there are three pages', () => expect(welcomePages, hasLength(3)));

  test('the pages mention both coffee and tea', () {
    final text = welcomePages
        .map((p) => '${p.title} ${p.body}'.toLowerCase())
        .join(' ');

    expect(text, contains('espresso'));
    expect(text, contains('coffee'));
    expect(text, contains('tea'));
    expect(text, contains('pantry'));
    expect(text, contains('repeat'));
  });

  testWidgets('starts on the first page, with Next and Skip', (tester) async {
    await _pump(tester);

    expect(find.text('Log every brew'), findsOneWidget);
    expect(find.byKey(const Key('welcome-next')), findsOneWidget);
    expect(find.byKey(const Key('welcome-skip')), findsOneWidget);
    expect(find.byKey(const Key('welcome-pantry')), findsNothing);
  });

  testWidgets('Next goes through the pages in order', (tester) async {
    await _pump(tester);

    await _next(tester);
    expect(find.text('Keep your beans and teas in the Pantry'), findsOneWidget);

    await _next(tester);
    expect(find.text('Repeat it, then change one thing'), findsOneWidget);
  });

  testWidgets('swiping also moves between pages', (tester) async {
    await _pump(tester);

    await tester.fling(
      find.byKey(const Key('welcome-page-0')),
      const Offset(-400, 0),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.text('Keep your beans and teas in the Pantry'), findsOneWidget);
  });

  testWidgets('the last page offers the Pantry or Not now', (tester) async {
    await _pump(tester);
    await _next(tester);
    await _next(tester);

    expect(find.byKey(const Key('welcome-next')), findsNothing);
    expect(find.byKey(const Key('welcome-pantry')), findsOneWidget);
    expect(find.byKey(const Key('welcome-done')), findsOneWidget);
  });

  testWidgets('the dot of the current page is the wide one', (tester) async {
    await _pump(tester);

    double width(int i) =>
        tester.getSize(find.byKey(Key('welcome-dot-$i'))).width;
    expect(width(0), greaterThan(width(1)));

    await _next(tester);
    expect(width(1), greaterThan(width(0)));
    expect(width(1), greaterThan(width(2)));
  });

  testWidgets('Skip finishes without the Pantry, from any page', (
    tester,
  ) async {
    await _pump(tester);
    await _next(tester);

    await tester.tap(find.byKey(const Key('welcome-skip')));

    expect(_finished, [false]);
  });

  testWidgets('Open the Pantry finishes asking for the Pantry', (tester) async {
    await _pump(tester);
    await _next(tester);
    await _next(tester);

    await tester.tap(find.byKey(const Key('welcome-pantry')));

    expect(_finished, [true]);
  });

  testWidgets('Not now finishes without the Pantry', (tester) async {
    await _pump(tester);
    await _next(tester);
    await _next(tester);

    await tester.tap(find.byKey(const Key('welcome-done')));

    expect(_finished, [false]);
  });
}
