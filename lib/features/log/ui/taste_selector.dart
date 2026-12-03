import 'package:material_ui/material_ui.dart';

import '../../brews/domain/brew_method.dart';
import '../../brews/domain/taste.dart';

/// Pick how the brew tasted, from the options for its drink ([kind]).
/// Tapping the chosen chip again clears it.
class TasteSelector extends StatelessWidget {
  const TasteSelector({
    required this.kind,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Coffee or tea: decides which tastes are offered.
  final DrinkKind kind;

  final Taste? value;
  final ValueChanged<Taste?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final taste in Taste.forDrink(kind))
          ChoiceChip(
            label: Text(taste.label),
            selected: value == taste,
            onSelected: (selected) => onChanged(selected ? taste : null),
          ),
      ],
    );
  }
}
