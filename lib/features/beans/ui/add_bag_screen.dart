import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/bean_providers.dart';
import 'bag_form.dart';

/// Add a new bag to a bean, for when you buy more. Closes itself after saving.
class AddBagScreen extends ConsumerWidget {
  const AddBagScreen({required this.beanId, super.key});

  final String beanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add bag')),
      body: BagForm(
        beanId: beanId,
        submitLabel: 'Save bag',
        onSubmit: (bag) async {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);
          await ref.read(beanRepositoryProvider).addBag(bag);
          messenger.showSnackBar(const SnackBar(content: Text('Bag added')));
          navigator.pop();
        },
      ),
    );
  }
}
