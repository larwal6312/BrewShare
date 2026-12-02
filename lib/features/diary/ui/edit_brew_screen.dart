import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../brews/data/brew_providers.dart';
import '../../brews/domain/espresso_brew.dart';
import '../../log/ui/brew_form.dart';

/// Edit a logged shot. Closes itself after the changes are saved.
class EditBrewScreen extends ConsumerWidget {
  const EditBrewScreen({required this.brew, super.key});

  final EspressoBrew brew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit brew')),
      body: BrewForm(
        initial: brew,
        submitLabel: 'Save changes',
        onSubmit: (updated) async {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);
          await ref.read(brewRepositoryProvider).update(updated);
          messenger.showSnackBar(
            const SnackBar(content: Text('Changes saved')),
          );
          navigator.pop();
        },
      ),
    );
  }
}
