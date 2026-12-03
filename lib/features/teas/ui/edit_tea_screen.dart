import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/undo_snackbar.dart';
import '../data/tea_providers.dart';
import '../domain/tea.dart';
import 'tea_form.dart';

/// Edit or delete a tea.
///
/// Closes itself after saving or deleting. When it closes because the tea was
/// deleted, it hands back `true` so the page underneath can close too.
class EditTeaScreen extends ConsumerWidget {
  const EditTeaScreen({required this.tea, super.key});

  final Tea tea;

  /// Deletes the tea, goes back, and offers Undo. Its brews are kept.
  void _delete(BuildContext context, WidgetRef ref) {
    final repo = ref.read(teaRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);

    repo
        .delete(tea.id)
        .then((_) {
          showUndoSnackBar(
            messenger,
            message: 'Tea deleted',
            onUndo: () => repo.restore(tea.id),
          );
        })
        .catchError((Object _) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Could not delete the tea.')),
          );
        });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit tea'),
        actions: [
          IconButton(
            key: const Key('delete-button'),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: TeaForm(
        initial: tea,
        submitLabel: 'Save changes',
        onSubmit: (updated) async {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);
          await ref.read(teaRepositoryProvider).update(updated);
          messenger.showSnackBar(
            const SnackBar(content: Text('Changes saved')),
          );
          navigator.pop();
        },
      ),
    );
  }
}
