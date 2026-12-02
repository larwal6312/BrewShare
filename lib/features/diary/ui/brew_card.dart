import 'package:material_ui/material_ui.dart';

import '../../../core/format/number_format.dart';
import '../../../core/widgets/coffee_bean_icon.dart';
import '../../brews/domain/brew.dart';

/// One shot in the diary list.
class BrewCard extends StatelessWidget {
  const BrewCard({required this.brew, this.beanName, this.onTap, super.key});

  final Brew brew;

  /// Name of the bean used, if any. It becomes the card's title.
  final String? beanName;

  /// Called when the card is tapped, e.g. to open the brew.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final espresso = brew.espresso;
    final numbers = [
      '${formatNumber(brew.doseG)} g in',
      if (espresso != null) '${formatNumber(espresso.yieldG)} g out',
      if (espresso?.shotTimeS != null) '${espresso!.shotTimeS} s',
    ].join(', ');

    final ratio = brew.ratioLabel;
    final details = [
      // With a bean as the title, say what kind of drink it was here.
      if (beanName != null) 'Espresso',
      if (ratio != '-') ratio,
      if (brew.taste != null) brew.taste!.label,
    ].join(' · ');

    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      beanName ?? 'Espresso',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  if (brew.rating != null) _RatingBadge(rating: brew.rating!),
                ],
              ),
              const SizedBox(height: 2),
              Text(numbers, style: muted),
              if (details.isNotEmpty) Text(details, style: muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// A coffee bean followed by the rating, e.g. "8.5".
///
/// Screen readers hear "Rated 8.5 out of 10" instead of a bare number.
class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = formatNumber(rating);
    return Semantics(
      label: 'Rated $text out of 10',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CoffeeBeanIcon(
            color: theme.colorScheme.secondary,
            creaseColor: theme.colorScheme.surface,
          ),
          const SizedBox(width: 4),
          Text(text, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}
