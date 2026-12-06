import 'package:material_ui/material_ui.dart';

import '../../brews/domain/brew_method.dart';
import '../../brews/ui/brew_method_icon.dart';

/// The methods the Log form can record, in chip order. A method joins this
/// list once its fields are on the form.
///
/// Coffee first, from pressure to filter to immersion, then tea last since it
/// is a different drink. This is not the order of [BrewMethod.values], which
/// only ever grows at the end because the names are stored.
const loggableMethods = [
  BrewMethod.espresso,
  BrewMethod.pourOver,
  BrewMethod.drip,
  BrewMethod.frenchPress,
  BrewMethod.aeroPress,
  BrewMethod.coldBrew,
  BrewMethod.tea,
];

/// Pick how the brew is made, from a dropdown. One method is always chosen,
/// and it shows with its icon.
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
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Brew method',
        border: OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<BrewMethod>(
          key: const Key('method-field'),
          isExpanded: true,
          isDense: true,
          value: value,
          items: [
            for (final method in loggableMethods)
              DropdownMenuItem<BrewMethod>(
                key: Key('method-${method.name}'),
                value: method,
                child: Row(
                  children: [
                    methodIcon(method),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        method.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          // Choosing the shown method again keeps it.
          onChanged: (method) {
            if (method != null && method != value) onChanged(method);
          },
        ),
      ),
    );
  }
}
