import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the Log form's method dropdown and picks [name] (a [BrewMethod]
/// name like `pourOver`).
Future<void> pickMethod(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(const Key('method-field')));
  await tester.pumpAndSettle();
  // The chosen method is in the closed dropdown and in the open menu: the
  // menu's is last.
  await tester.tap(find.byKey(Key('method-$name')).last);
  await tester.pumpAndSettle();
}

/// The method the dropdown shows.
BrewMethod shownMethod(WidgetTester tester) => tester
    .widget<DropdownButton<BrewMethod>>(find.byKey(const Key('method-field')))
    .value!;

/// Whether the dropdown shows the method called [name].
bool methodSelected(WidgetTester tester, String name) =>
    shownMethod(tester).name == name;

/// Opens the method dropdown and picks the method shown as [label], like
/// `Pour-over`.
Future<void> pickMethodLabel(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(const Key('method-field')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}
