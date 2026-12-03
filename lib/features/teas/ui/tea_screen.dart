import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/date_format.dart';
import '../../../core/widgets/message_view.dart';
import '../../diary/ui/brew_card.dart';
import '../../diary/ui/brew_detail_screen.dart';
import '../data/tea_providers.dart';
import '../domain/tea.dart';
import 'edit_tea_screen.dart';

/// One tea: what it is and where it is from, and every brew made with it,
/// newest first.
class TeaScreen extends ConsumerWidget {
  const TeaScreen({required this.teaId, super.key});

  final String teaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teas = ref.watch(teasProvider);
    return teas.when(
      loading: () => const _Frame(
        title: 'Tea',
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const _Frame(
        title: 'Tea',
        child: MessageView(
          icon: Icons.error_outline,
          title: 'Could not load this tea',
          subtitle: 'Please close and reopen the app.',
        ),
      ),
      data: (list) {
        final matches = list.where((t) => t.id == teaId);
        if (matches.isEmpty) {
          return const _Frame(
            title: 'Tea',
            child: MessageView(
              icon: Icons.emoji_food_beverage_outlined,
              title: 'This tea no longer exists',
              subtitle: 'It may have been deleted.',
            ),
          );
        }
        return _Detail(tea: matches.first);
      },
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: child,
  );
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.tea});

  final Tea tea;

  Future<void> _edit(BuildContext context) async {
    final navigator = Navigator.of(context);
    final deleted = await navigator.push<bool>(
      MaterialPageRoute<bool>(builder: (_) => EditTeaScreen(tea: tea)),
    );
    // The tea is gone, so this page has nothing left to show.
    if (deleted == true && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final brews = ref.watch(teaBrewsProvider(tea.id));

    final about = [
      if (tea.type != null) tea.type!.label,
      if (tea.vendor != null) tea.vendor!,
      if (tea.origin != null) tea.origin!,
      if (tea.harvestYear != null) '${tea.harvestYear}',
    ].join(' · ');

    return Scaffold(
      appBar: AppBar(
        title: Text(tea.name),
        actions: [
          IconButton(
            key: const Key('edit-tea-button'),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: () => _edit(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (about.isNotEmpty) Text(about, style: muted),
          const SizedBox(height: 16),
          Text('Brews', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (brews.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No brews with this tea yet.',
                key: const Key('no-brews-note'),
                style: muted,
              ),
            )
          else
            for (final brew in brews)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        formatDateTime(brew.brewedAt),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    BrewCard(
                      brew: brew,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BrewDetailScreen(brewId: brew.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
