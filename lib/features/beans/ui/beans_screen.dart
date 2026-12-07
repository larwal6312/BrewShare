import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/widgets/message_view.dart';
import '../data/bean_providers.dart';
import 'add_bean_screen.dart';
import 'bean_card.dart';
import 'bean_screen.dart';

/// The bean library: every bag you have, with how fresh it is and how much
/// is left.
class BeansScreen extends ConsumerWidget {
  const BeansScreen({this.bottom, super.key});

  /// Shown under the title, like the Pantry's Coffee / Tea switch.
  final PreferredSizeWidget? bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beans = ref.watch(beansProvider);
    final now = ref.watch(nowProvider)();
    final used = ref.watch(bagUsageProvider);
    final bags = ref.watch(currentBagsProvider);
    final usedUp = ref.watch(allUsedUpBeanIdsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Your beans'), bottom: bottom),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-bean-button'),
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const AddBeanScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Add bean'),
      ),
      body: beans.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const MessageView(
          icon: Icons.error_outline,
          title: 'Could not load your beans',
          subtitle: 'Please close and reopen the app.',
        ),
        data: (list) {
          if (list.isEmpty) {
            return const MessageView(
              icon: Icons.coffee_outlined,
              title: 'No beans yet',
              subtitle:
                  'Add the coffee you are using, then pick it when you log.',
            );
          }
          return ListView.separated(
            // Extra room at the bottom so the last card clears the button.
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => BeanCard(
              bean: list[i],
              now: now,
              bag: bags[list[i].id],
              allUsedUp: usedUp.contains(list[i].id),
              usedG: used[bags[list[i].id]?.id] ?? 0,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BeanScreen(beanId: list[i].id),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
