import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/hints/domain/dial_in_hint.dart';
import 'package:brewshare/features/hints/ui/dial_in_hint_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _hint = DialInHint(
  forBrewId: 'a',
  taste: Taste.sour,
  message: 'Last shot was sour. Try a finer grind.',
  alsoTry: [Lever.longerShot, Lever.hotterBrew],
);

Future<void> _pump(
  WidgetTester tester,
  DialInHint hint, {
  VoidCallback? onDismiss,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: DialInHintCard(hint: hint, onDismiss: onDismiss),
    ),
  ),
);

void main() {
  testWidgets('shows the message and the other things to try', (tester) async {
    await _pump(tester, _hint);

    expect(find.text('Last shot was sour. Try a finer grind.'), findsOneWidget);
    expect(find.text('Or try a longer shot or a hotter brew.'), findsOneWidget);
  });

  testWidgets('no "Or try" line when there is nothing else', (tester) async {
    await _pump(
      tester,
      const DialInHint(forBrewId: 'a', taste: Taste.balanced, message: 'Nice.'),
    );

    expect(find.byKey(const Key('hint-also')), findsNothing);
  });

  testWidgets('has no close button without onDismiss', (tester) async {
    await _pump(tester, _hint);

    expect(find.byKey(const Key('hint-dismiss-button')), findsNothing);
  });

  testWidgets('the close button calls onDismiss', (tester) async {
    var dismissed = 0;
    await _pump(tester, _hint, onDismiss: () => dismissed++);

    await tester.tap(find.byKey(const Key('hint-dismiss-button')));

    expect(dismissed, 1);
  });
}
