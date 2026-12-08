import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/diary/ui/brew_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, {String? notes}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: BrewCard(
        brew: Brew(
          id: '1',
          brewedAt: DateTime(2026, 12, 8, 8),
          doseG: 18,
          details: const EspressoDetails(yieldG: 36),
          notes: notes,
        ),
      ),
    ),
  ),
);

void main() {
  final icon = find.byKey(const Key('note-icon'));

  testWidgets('a brew with a note shows the note icon', (tester) async {
    await _pump(tester, notes: 'Juicy, try finer');

    expect(icon, findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Has a note')), findsOneWidget);
  });

  testWidgets('a brew without a note does not', (tester) async {
    await _pump(tester);

    expect(icon, findsNothing);
  });

  testWidgets('a blank note does not count', (tester) async {
    await _pump(tester, notes: '  \n ');

    expect(icon, findsNothing);
  });
}
