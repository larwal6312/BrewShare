import 'package:material_ui/material_ui.dart';

import '../../../core/format/number_format.dart';
import '../../brews/domain/addition_text.dart';
import '../../brews/domain/brew.dart';
import '../../brews/domain/brew_details.dart';
import '../../brews/domain/brew_method.dart';
import '../../brews/ui/brew_method_icon.dart';
import '../../brews/ui/rating_icon.dart';

/// One brew in the diary list.
///
/// Every card shows its method's icon, and its name (in the title when there
/// is no bean or tea), and the numbers in that method's terms.
class BrewCard extends StatelessWidget {
  const BrewCard({
    required this.brew,
    this.beanName,
    this.teaName,
    this.onTap,
    super.key,
  });

  final Brew brew;

  /// Name of the bean used, if any. It becomes the card's title.
  final String? beanName;

  /// Name of the tea used, if any. It becomes the card's title.
  final String? teaName;

  /// Called when the card is tapped, e.g. to open the brew.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final numbers = switch (brew.details) {
      EspressoDetails(:final yieldG, :final shotTimeS) => [
        '${formatNumber(brew.doseG)} g in',
        '${formatNumber(yieldG)} g out',
        if (shotTimeS != null) '$shotTimeS s',
      ],
      PourOverDetails(:final waterG, :final totalTimeS) => [
        '${formatNumber(brew.doseG)} g coffee',
        '${formatNumber(waterG)} g water',
        if (totalTimeS != null) formatMinutes(totalTimeS),
      ],
      TeaDetails(:final waterG, :final steepS, :final additions) => [
        '${formatNumber(brew.doseG)} g leaf',
        '${formatNumber(waterG)} ml',
        if (steepS != null) formatMinutes(steepS),
        if (additions.isNotEmpty) additionsPhrase(additions),
      ],
      GongfuDetails(:final vesselMl, :final steeps) => [
        '${formatNumber(brew.doseG)} g leaf',
        '${formatNumber(vesselMl)} ml',
        if (steeps.isNotEmpty)
          steeps.length == 1 ? '1 steep' : '${steeps.length} steeps',
      ],
      DripDetails(:final waterG, :final brewTimeS) => [
        '${formatNumber(brew.doseG)} g coffee',
        '${formatNumber(waterG)} g water',
        if (brewTimeS != null) formatMinutes(brewTimeS),
      ],
      FrenchPressDetails(:final waterG, :final steepS) => [
        '${formatNumber(brew.doseG)} g coffee',
        '${formatNumber(waterG)} g water',
        if (steepS != null) formatMinutes(steepS),
      ],
      ColdBrewDetails(
        :final waterG,
        :final steepS,
        :final concentrate,
        :final dilutionG,
      ) =>
        [
          '${formatNumber(brew.doseG)} g coffee',
          '${formatNumber(waterG)} g water',
          if (steepS != null) formatHours(steepS),
          if (concentrate) 'concentrate',
          if (concentrate && dilutionG != null)
            '${formatNumber(dilutionG)} g to dilute',
        ],
      AeroPressDetails(:final waterG, :final brewTimeS, :final inverted) => [
        '${formatNumber(brew.doseG)} g coffee',
        '${formatNumber(waterG)} g water',
        if (brewTimeS != null) formatMinutes(brewTimeS),
        if (inverted) 'inverted',
      ],
    }.join(', ');
    // The machine follows the numbers: "30 g coffee, 500 g water · Moccamaster".
    final machine = brew.drip?.machine;
    final numbersLine = machine == null ? numbers : '$numbers · $machine';
    final method = brew.method;
    final title = beanName ?? teaName;

    final ratio = brew.ratioLabel;
    final details = [
      // With a bean or tea as the title, say what kind of brew it was here.
      if (title != null) method.label,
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
                      title ?? method.label,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  if (brew.rating != null)
                    _RatingBadge(rating: brew.rating!, kind: method.kind),
                ],
              ),
              const SizedBox(height: 2),
              Text(numbersLine, style: muted),
              Row(
                children: [
                  methodIcon(
                    method,
                    key: const Key('method-icon'),
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  if (details.isNotEmpty)
                    Expanded(child: Text(details, style: muted))
                  else
                    const Spacer(),
                  // So a note can be spotted without opening the brew.
                  if (brew.notes?.trim().isNotEmpty ?? false) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.sticky_note_2_outlined,
                      key: const Key('note-icon'),
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                      semanticLabel: 'Has a note',
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A coffee bean (or a leaf, for tea) followed by the rating, e.g. "8.5".
///
/// Screen readers hear "Rated 8.5 out of 10" instead of a bare number.
class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating, required this.kind});

  final double rating;
  final DrinkKind kind;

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
          RatingIcon(kind: kind),
          const SizedBox(width: 4),
          Text(text, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}
