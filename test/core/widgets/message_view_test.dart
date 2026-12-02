import 'package:brewshare/core/widgets/message_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the icon, title and subtitle', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MessageView(
            icon: Icons.coffee_outlined,
            title: 'Nothing here',
            subtitle: 'Add something.',
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.coffee_outlined), findsOneWidget);
    expect(find.text('Nothing here'), findsOneWidget);
    expect(find.text('Add something.'), findsOneWidget);
  });
}
