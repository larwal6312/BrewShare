import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/bean_providers.dart';
import 'bean_form.dart';

/// Add a bean to the library, with its first bag. Closes itself after the
/// bean is saved.
class AddBeanScreen extends ConsumerWidget {
  const AddBeanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add bean')),
      body: BeanForm(
        submitLabel: 'Save bean',
        includeBag: true,
        onSubmit: (bean, bag) async {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);
          await ref.read(beanRepositoryProvider).add(bean, bag!);
          messenger.showSnackBar(const SnackBar(content: Text('Bean saved')));
          navigator.pop();
        },
      ),
    );
  }
}
