import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/undo_snackbar.dart';
import '../data/bean_providers.dart';
import '../domain/bean.dart';
import 'bean_form.dart';

/// Edit or delete a bean (the coffee itself: name, roaster, origin, roast
/// level). Its bags are edited on their own.
///
/// Closes itself after saving or deleting. When it closes because the bean was
/// deleted, it hands back `true` so the page underneath can close too.
class EditBeanScreen extends ConsumerWidget {
  const EditBeanScreen({required this.bean, super.key});

  final Bean bean;

  /// Deletes the bean and its bags, goes back, and offers Undo.
  void _delete(BuildContext context, WidgetRef ref) {
    final repo = ref.read(beanRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);

    repo
        .delete(bean.id)
        .then((_) {
          showUndoSnackBar(
            messenger,
            message: 'Bean deleted',
            onUndo: () => repo.restore(bean.id),
          );
        })
        .catchError((Object _) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Could not delete the bean.')),
          );
        });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit bean'),
        actions: [
          IconButton(
            key: const Key('delete-button'),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: BeanForm(
        initial: bean,
        submitLabel: 'Save changes',
        onSubmit: (updated, _) async {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);
          await ref.read(beanRepositoryProvider).update(updated);
          messenger.showSnackBar(
            const SnackBar(content: Text('Changes saved')),
          );
          navigator.pop();
        },
      ),
    );
  }
}
