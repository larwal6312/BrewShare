import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/widgets/message_view.dart';
import '../../beans/data/bean_providers.dart';
import '../../teas/data/tea_providers.dart';
import '../../brews/data/brew_providers.dart';
import '../../guide/data/guide_progress.dart';
import '../../guide/ui/guide_tip_card.dart';
import '../../guide/ui/welcome_screen.dart';
import '../../../core/navigation/tab_request.dart';
import '../../log/data/repeat_request.dart';
import '../domain/diary_section.dart';
import 'brew_card.dart';
import 'brew_detail_screen.dart';

/// Home screen: every logged shot, grouped by day.
class DiaryScreen extends ConsumerWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brews = ref.watch(brewsProvider);
    final now = ref.watch(nowProvider)();
    final beanNames = ref.watch(beanNamesProvider);
    final teaNames = ref.watch(teaNamesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your diary'),
        actions: [
          IconButton(
            key: const Key('help-button'),
            icon: const Icon(Icons.help_outline),
            tooltip: 'How Brewshare works',
            onPressed: () => _showWelcome(context, ref),
          ),
          if (brews.value?.isNotEmpty ?? false)
            TextButton.icon(
              key: const Key('repeat-last-button'),
              icon: const Icon(Icons.repeat),
              label: const Text('Repeat last'),
              onPressed: () => ref
                  .read(repeatRequestProvider.notifier)
                  .request(brews.value!.first),
            ),
        ],
      ),
      body: brews.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const MessageView(
          icon: Icons.error_outline,
          title: 'Could not load your diary',
          subtitle: 'Please close and reopen the app.',
        ),
        data: (list) {
          if (list.isEmpty) {
            return const MessageView(
              icon: Icons.coffee_outlined,
              title: 'No brews yet',
              subtitle: 'Tap Log to record your first brew.',
            );
          }
          final guide = ref.watch(guideProgressProvider);
          final brewList = _BrewList(
            sections: groupBrewsByDay(list, now),
            beanNames: beanNames,
            teaNames: teaNames,
          );
          // Once, after the first brew: what to do with the Diary.
          if (!guide.loaded || guide.hasSeen(GuideStep.diaryTip)) {
            return brewList;
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: GuideTipCard(
                  key: const Key('diary-tip'),
                  icon: Icons.repeat,
                  message:
                      'Tap a brew to see all of it. Use Repeat to brew it '
                      'again and change one thing.',
                  onDismiss: () => ref
                      .read(guideProgressProvider.notifier)
                      .markSeen(GuideStep.diaryTip),
                ),
              ),
              Expanded(child: brewList),
            ],
          );
        },
      ),
    );
  }
}

/// The welcome pages again, from the Help button. Done or Skip closes them;
/// the Pantry button also switches to the Pantry tab.
void _showWelcome(BuildContext context, WidgetRef ref) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (routeContext) => WelcomeScreen(
        onFinish: ({required bool openPantry}) {
          if (openPantry) {
            ref.read(tabRequestProvider.notifier).request(AppTab.pantry);
          }
          Navigator.of(routeContext).pop();
        },
      ),
    ),
  );
}

class _BrewList extends StatelessWidget {
  const _BrewList({
    required this.sections,
    required this.beanNames,
    required this.teaNames,
  });

  final List<DiarySection> sections;
  final Map<String, String> beanNames;
  final Map<String, String> teaNames;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        for (final section in sections) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(
              section.label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final brew in section.brews)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: BrewCard(
                brew: brew,
                beanName: beanNames[brew.beanId],
                teaName: teaNames[brew.teaId],
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BrewDetailScreen(brewId: brew.id),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
