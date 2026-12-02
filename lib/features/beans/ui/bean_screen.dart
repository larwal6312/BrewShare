import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/widgets/message_view.dart';
import '../data/bean_providers.dart';
import '../domain/bag.dart';
import '../domain/bag_selection.dart';
import '../domain/bean.dart';
import 'add_bag_screen.dart';
import 'bag_tile.dart';
import 'edit_bag_screen.dart';
import 'edit_bean_screen.dart';

/// One bean and all its bags, oldest first (the order they get used), with a
/// button to add a new bag when you buy more.
class BeanScreen extends ConsumerWidget {
  const BeanScreen({required this.beanId, super.key});

  final String beanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beans = ref.watch(beansProvider);
    return beans.when(
      loading: () => const _Frame(
        title: 'Bean',
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const _Frame(
        title: 'Bean',
        child: MessageView(
          icon: Icons.error_outline,
          title: 'Could not load this bean',
          subtitle: 'Please close and reopen the app.',
        ),
      ),
      data: (list) {
        final matches = list.where((b) => b.id == beanId);
        if (matches.isEmpty) {
          return const _Frame(
            title: 'Bean',
            child: MessageView(
              icon: Icons.coffee_outlined,
              title: 'This bean no longer exists',
              subtitle: 'It may have been deleted.',
            ),
          );
        }
        return _Detail(bean: matches.first);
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
  const _Detail({required this.bean});

  final Bean bean;

  Future<void> _edit(BuildContext context) async {
    final navigator = Navigator.of(context);
    final deleted = await navigator.push<bool>(
      MaterialPageRoute<bool>(builder: (_) => EditBeanScreen(bean: bean)),
    );
    // The bean is gone, so this page has nothing left to show.
    if (deleted == true && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final now = ref.watch(nowProvider)();
    final used = ref.watch(bagUsageProvider);
    final removal = ref.watch(bagRemovalDatesProvider);
    final allBags = ref.watch(bagsProvider).value ?? const <Bag>[];
    final bags = oldestFirst(allBags.where((b) => b.beanId == bean.id));
    final current = currentBag(bags, used);

    final about = [
      if (bean.roaster != null) bean.roaster!,
      if (bean.origin != null) bean.origin!,
      if (bean.roastLevel != null) bean.roastLevel!.label,
    ].join(' · ');

    return Scaffold(
      appBar: AppBar(
        title: Text(bean.name),
        actions: [
          IconButton(
            key: const Key('edit-bean-button'),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit',
            onPressed: () => _edit(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-bag-button'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AddBagScreen(beanId: bean.id),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add bag'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          if (about.isNotEmpty) Text(about, style: muted),
          const SizedBox(height: 16),
          Text('Bags', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (bags.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No bags yet. Add one when you buy this coffee.',
                key: const Key('no-bags-note'),
                style: muted,
              ),
            )
          else
            for (final bag in bags)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: BagTile(
                  bag: bag,
                  now: now,
                  usedG: used[bag.id] ?? 0,
                  isCurrent: bag.id == current?.id,
                  removalDate: removal[bag.id],
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EditBagScreen(bag: bag),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
