import 'package:brewshare/core/widgets/undo_snackbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ScaffoldMessengerState> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(home: Scaffold(body: SizedBox.expand())),
  );
  return ScaffoldMessenger.of(tester.element(find.byType(Scaffold)));
}

void main() {
  test('Undo lasts 8 seconds', () {
    expect(undoWindow, const Duration(seconds: 8));
  });

  testWidgets('shows the message with an Undo button', (tester) async {
    final messenger = await _pump(tester);

    showUndoSnackBar(messenger, message: 'Thing deleted', onUndo: () {});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Thing deleted'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('tapping Undo calls the callback once and hides the message', (
    tester,
  ) async {
    final messenger = await _pump(tester);
    var undone = 0;
    showUndoSnackBar(
      messenger,
      message: 'Thing deleted',
      onUndo: () => undone++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(undone, 1);
    expect(find.text('Thing deleted'), findsNothing);
  });

  testWidgets('stays for about 8 seconds, then goes without being tapped', (
    tester,
  ) async {
    final messenger = await _pump(tester);
    var undone = 0;
    showUndoSnackBar(
      messenger,
      message: 'Thing deleted',
      onUndo: () => undone++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.pump(const Duration(milliseconds: 6500)); // ~7 s
    expect(find.text('Undo'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3)); // ~10 s
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    expect(undone, 0);
  });

  testWidgets('replaces a message that is already showing, straight away', (
    tester,
  ) async {
    final messenger = await _pump(tester);
    messenger.showSnackBar(const SnackBar(content: Text('Changes saved')));
    await tester.pump();

    showUndoSnackBar(messenger, message: 'Thing deleted', onUndo: () {});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Thing deleted'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('also drops messages waiting in the queue', (tester) async {
    final messenger = await _pump(tester);
    messenger.showSnackBar(const SnackBar(content: Text('One')));
    messenger.showSnackBar(const SnackBar(content: Text('Two')));
    await tester.pump();

    showUndoSnackBar(messenger, message: 'Thing deleted', onUndo: () {});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 12));
    await tester.pumpAndSettle();

    expect(find.text('One'), findsNothing);
    expect(find.text('Two'), findsNothing);
  });
}
