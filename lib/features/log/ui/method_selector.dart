import 'package:material_ui/material_ui.dart';

import '../../brews/domain/brew_method.dart';
import '../../brews/ui/brew_method_icon.dart';

/// The methods the Log form can record, in chip order. A method joins this
/// list once its fields are on the form.
const loggableMethods = [
  BrewMethod.espresso,
  BrewMethod.pourOver,
  BrewMethod.tea,
  BrewMethod.drip,
  BrewMethod.frenchPress,
  BrewMethod.aeroPress,
];

/// Pick how the brew is made. One method is always chosen.
class MethodSelector extends StatelessWidget {
  const MethodSelector({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final BrewMethod value;
  final ValueChanged<BrewMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final method in loggableMethods)
          ChoiceChip(
            key: Key('method-${method.name}'),
            avatar: methodIcon(method),
            label: Text(method.label),
            selected: value == method,
            // The fill shows the choice; a tick would cover the method icon.
            showCheckmark: false,
            // Tapping the chosen method again keeps it.
            onSelected: (_) {
              if (method != value) onChanged(method);
            },
          ),
      ],
    );
  }
}
