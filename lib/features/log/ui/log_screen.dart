import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../brews/data/brew_providers.dart';
import '../../guide/data/guide_progress.dart';
import '../../guide/ui/guide_tip_card.dart';
import 'brew_form.dart';

/// The Log tab: a form for logging a new espresso shot.
class LogScreen extends ConsumerWidget {
  const LogScreen({this.onSaved, super.key});

  /// Called after a shot is saved, e.g. to switch to the Diary tab.
  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Until the first brew is saved: what to fill in.
    final guide = ref.watch(guideProgressProvider);
    final noBrewsYet = ref.watch(brewsProvider).value?.isEmpty ?? false;
    final showTip =
        guide.loaded && !guide.hasSeen(GuideStep.logTip) && noBrewsYet;
    final form = BrewForm(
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
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Log a brew')),
      body: showTip
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: GuideTipCard(
                    key: const Key('log-tip'),
                    message:
                        'Choose how you brewed, enter your dose and water, '
                        'then save. Everything else is optional.',
                    onDismiss: () => ref
                        .read(guideProgressProvider.notifier)
                        .markSeen(GuideStep.logTip),
                  ),
                ),
                Expanded(child: form),
              ],
            )
          : form,
    );
  }
}
