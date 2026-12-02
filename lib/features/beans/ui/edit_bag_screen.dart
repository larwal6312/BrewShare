import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/undo_snackbar.dart';
import '../data/bean_providers.dart';
import '../domain/bag.dart';
import 'bag_form.dart';

/// Edit or delete one bag. Closes itself after saving or deleting.
class EditBagScreen extends ConsumerWidget {
  const EditBagScreen({required this.bag, super.key});

  final Bag bag;

  /// Deletes the bag, goes back, and offers Undo.
  void _delete(BuildContext context, WidgetRef ref) {
    final repo = ref.read(beanRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();

    repo
        .deleteBag(bag.id)
        .then((_) {
          showUndoSnackBar(
            messenger,
            message: 'Bag deleted',
            onUndo: () => repo.restoreBag(bag.id),
          );
        })
        .catchError((Object _) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Could not delete the bag.')),
          );
        });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit bag'),
        actions: [
          IconButton(
            key: const Key('delete-button'),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: BagForm(
        beanId: bag.beanId,
        initial: bag,
        submitLabel: 'Save changes',
        onSubmit: (updated) async {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);
          await ref.read(beanRepositoryProvider).updateBag(updated);
          messenger.showSnackBar(
            const SnackBar(content: Text('Changes saved')),
          );
          navigator.pop();
        },
      ),
    );
  }
}
