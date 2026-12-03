import 'package:brewshare/features/teas/domain/tea.dart';
import 'package:brewshare/features/teas/ui/tea_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Tea tea, {VoidCallback? onTap}) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeaCard(tea: tea, onTap: onTap),
        ),
      ),
    );

void main() {
  testWidgets('shows the name, type and where it is from', (tester) async {
    await _pump(
      tester,
      const Tea(
        id: 'a',
        name: 'Da Hong Pao',
        type: TeaType.oolong,
        vendor: 'Yunnan Sourcing',
        origin: 'Wuyi, China',
        harvestYear: 2025,
      ),
    );

    expect(find.text('Da Hong Pao'), findsOneWidget);
    expect(find.text('Oolong'), findsOneWidget);
    expect(find.text('Yunnan Sourcing · Wuyi, China · 2025'), findsOneWidget);
  });

  testWidgets('leaves out what is not known', (tester) async {
    await _pump(tester, const Tea(id: 'a', name: 'Sencha', origin: 'Shizuoka'));

    expect(find.text('Sencha'), findsOneWidget);
    expect(find.text('Shizuoka'), findsOneWidget);
    expect(find.byType(Text), findsNWidgets(2));
  });

  testWidgets('a tea with only a name shows only the name', (tester) async {
    await _pump(tester, const Tea(id: 'a', name: 'Sencha'));

    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('tapping calls onTap', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      const Tea(id: 'a', name: 'Sencha'),
      onTap: () => taps++,
    );

    await tester.tap(find.byType(TeaCard));

    expect(taps, 1);
  });
}
