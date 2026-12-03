import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../beans/ui/beans_screen.dart';
import '../../brews/domain/brew_method.dart';
import '../../teas/ui/teas_screen.dart';
import '../data/pantry_side.dart';

/// The Pantry tab: your beans or your teas, with a switch between them under
/// the title.
class PantryScreen extends ConsumerWidget {
  const PantryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(pantrySideProvider)) {
      DrinkKind.coffee => const BeansScreen(bottom: PantrySwitch()),
      DrinkKind.tea => const TeasScreen(bottom: PantrySwitch()),
    };
  }
}

/// Coffee / Tea, shown under the Pantry's title.
class PantrySwitch extends ConsumerWidget implements PreferredSizeWidget {
  const PantrySwitch({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final side = ref.watch(pantrySideProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<DrinkKind>(
          key: const Key('pantry-switch'),
          segments: const [
            ButtonSegment(
              value: DrinkKind.coffee,
              label: Text('Coffee', key: Key('pantry-coffee')),
              icon: Icon(Icons.coffee_outlined),
            ),
            ButtonSegment(
              value: DrinkKind.tea,
              label: Text('Tea', key: Key('pantry-tea')),
              icon: Icon(Icons.emoji_food_beverage_outlined),
            ),
          ],
          selected: {side},
          // The icons already say which side is which; a tick would replace
          // the chosen one.
          showSelectedIcon: false,
          onSelectionChanged: (picked) =>
              ref.read(pantrySideProvider.notifier).show(picked.single),
        ),
      ),
    );
  }
}
