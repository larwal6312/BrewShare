import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/message_view.dart';
import '../data/tea_providers.dart';
import 'tea_card.dart';

/// The tea library: every tea you have, by name.
class TeasScreen extends ConsumerWidget {
  const TeasScreen({this.bottom, super.key});

  /// Shown under the title, like the Pantry's Coffee / Tea switch.
  final PreferredSizeWidget? bottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teas = ref.watch(teasProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Your teas'), bottom: bottom),
      body: teas.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const MessageView(
          icon: Icons.error_outline,
          title: 'Could not load your teas',
          subtitle: 'Please close and reopen the app.',
        ),
        data: (list) {
          if (list.isEmpty) {
            return const MessageView(
              icon: Icons.emoji_food_beverage_outlined,
              title: 'No teas yet',
              subtitle: 'Add the tea you are drinking.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => TeaCard(tea: list[i]),
          );
        },
      ),
    );
  }
}
