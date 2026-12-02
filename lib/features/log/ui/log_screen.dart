import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../brews/data/brew_providers.dart';
import 'brew_form.dart';

/// The Log tab: a form for logging a new espresso shot.
class LogScreen extends ConsumerWidget {
  const LogScreen({this.onSaved, super.key});

  /// Called after a shot is saved, e.g. to switch to the Diary tab.
  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log a brew')),
      body: BrewForm(
        submitLabel: 'Save brew',
        resetAfterSubmit: true,
        acceptRepeat: true,
        showTimer: true,
        showHint: true,
        onSubmit: (brew) async {
          final messenger = ScaffoldMessenger.of(context);
          await ref.read(brewRepositoryProvider).add(brew);
          messenger.showSnackBar(const SnackBar(content: Text('Brew saved')));
          onSaved?.call();
        },
      ),
    );
  }
}
