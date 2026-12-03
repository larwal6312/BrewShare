import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/tea_providers.dart';
import 'tea_form.dart';

/// Add a tea to the library. Closes itself after the tea is saved.
class AddTeaScreen extends ConsumerWidget {
  const AddTeaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add tea')),
      body: TeaForm(
        submitLabel: 'Save tea',
        onSubmit: (tea) async {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);
          await ref.read(teaRepositoryProvider).add(tea);
          messenger.showSnackBar(const SnackBar(content: Text('Tea saved')));
          navigator.pop();
        },
      ),
    );
  }
}
