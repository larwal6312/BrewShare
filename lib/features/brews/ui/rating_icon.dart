import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/coffee_bean_icon.dart';
import '../domain/brew_method.dart';

/// The small mark shown next to a rating: a coffee bean for coffee, a leaf
/// for tea. Drawn in the accent colour.
class RatingIcon extends StatelessWidget {
  const RatingIcon({required this.kind, this.size = 18, super.key});

  final DrinkKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (kind) {
      DrinkKind.coffee => CoffeeBeanIcon(
        color: scheme.secondary,
        creaseColor: scheme.surface,
        size: size,
      ),
      DrinkKind.tea => Icon(Icons.eco, color: scheme.secondary, size: size),
    };
  }
}
