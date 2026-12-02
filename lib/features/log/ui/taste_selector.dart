import 'package:material_ui/material_ui.dart';

import '../../brews/domain/taste.dart';

/// Pick how the shot tasted. Tapping the chosen chip again clears it.
class TasteSelector extends StatelessWidget {
  const TasteSelector({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Taste? value;
  final ValueChanged<Taste?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final taste in Taste.values)
          ChoiceChip(
            label: Text(taste.label),
            selected: value == taste,
            onSelected: (selected) => onChanged(selected ? taste : null),
          ),
      ],
    );
  }
}
