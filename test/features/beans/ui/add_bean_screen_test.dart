import 'package:brewshare/core/ids/id_provider.dart';
import 'package:brewshare/features/beans/data/bean_providers.dart';
import 'package:brewshare/features/beans/domain/bean.dart';
import 'package:brewshare/features/beans/ui/add_bean_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_bean_repository.dart';

Future<void> _open(WidgetTester tester, FakeBeanRepository repo) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        beanRepositoryProvider.overrideWithValue(repo),
        idGeneratorProvider.overrideWithValue(() => 'new-bean'),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AddBeanScreen(),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the form with a Save bean button', (tester) async {
    await _open(tester, FakeBeanRepository());

    expect(find.text('Add bean'), findsOneWidget);
    expect(find.text('Save bean'), findsOneWidget);
  });

  testWidgets('saves the bean, shows a message and closes', (tester) async {
    final repo = FakeBeanRepository();
    await _open(tester, repo);

    await tester.enterText(find.byKey(const Key('name-field')), 'Guji');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(repo.beans, [const Bean(id: 'new-bean', name: 'Guji')]);
    expect(find.byType(AddBeanScreen), findsNothing);
    expect(find.text('Bean saved'), findsOneWidget);
  });

  testWidgets('stays open when the form is not valid', (tester) async {
    final repo = FakeBeanRepository();
    await _open(tester, repo);

    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.byType(AddBeanScreen), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    expect(repo.beans, isEmpty);
  });

  testWidgets('stays open with an error when saving fails', (tester) async {
    await _open(tester, FailingAddBeanRepository());

    await tester.enterText(find.byKey(const Key('name-field')), 'Guji');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.byType(AddBeanScreen), findsOneWidget);
    expect(find.text('Could not save the bean. Try again.'), findsOneWidget);
  });
}
