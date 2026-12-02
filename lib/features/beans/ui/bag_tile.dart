import 'package:material_ui/material_ui.dart';

import '../../../core/format/date_format.dart';
import '../../../core/format/number_format.dart';
import '../domain/bag.dart';
import '../domain/bag_label.dart';
import '../domain/roast_age.dart';

/// One bag of a bean in the bean's list of bags.
class BagTile extends StatelessWidget {
  const BagTile({
    required this.bag,
    required this.now,
    this.usedG = 0,
    this.isCurrent = false,
    this.removalDate,
    this.onTap,
    super.key,
  });

  final Bag bag;

  /// The current time, used for the days-off-roast line.
  final DateTime now;

  /// Grams used up from this bag by logged shots.
  final double usedG;

  /// Whether this is the bag shots are being counted against right now.
  final bool isCurrent;

  /// When a used-up bag will be taken out of the list. Null for a bag that
  /// still has beans left.
  final DateTime? removalDate;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final roast = bag.roastDate;
    final title = bagLabel(bag);
    final days = daysSinceRoast(roast, now);
    final left = bag.leftG(usedG);
    final fraction = bag.leftFraction(usedG);
    final usedUp = bag.isUsedUp(usedG);
    final today = DateTime(now.year, now.month, now.day);
    final removal = removalDate;
    final usedUpNote = removal != null && removal.isAfter(today)
        ? 'Used up. Removed on ${formatDate(removal)}'
        : 'Used up. Removed soon';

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
                      title,
                      style: usedUp
                          // Struck through and quiet: it is finished.
                          ? theme.textTheme.titleSmall?.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: theme.colorScheme.onSurfaceVariant,
                            )
                          : theme.textTheme.titleSmall,
                    ),
                  ),
                  if (isCurrent && !usedUp)
                    Text(
                      'In use',
                      key: const Key('in-use-label'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                ],
              ),
              if (usedUp)
                Text(usedUpNote, key: const Key('used-up-note'), style: muted)
              else if (days != null)
                Text(roastAgeLabel(days), style: muted),
              if (!usedUp && fraction != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: fraction,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('${formatNumber(left!)} g left', style: muted),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
