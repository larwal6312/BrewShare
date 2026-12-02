import 'package:material_ui/material_ui.dart';

import '../../../core/format/number_format.dart';
import '../domain/bag.dart';
import '../domain/bean.dart';
import '../domain/roast_age.dart';

/// One bean in the library list, showing the bag in use.
class BeanCard extends StatelessWidget {
  const BeanCard({
    required this.bean,
    required this.now,
    this.bag,
    this.allUsedUp = false,
    this.usedG = 0,
    this.onTap,
    super.key,
  });

  final Bean bean;

  /// The current time, used for the days-off-roast line.
  final DateTime now;

  /// The bag being used. Its roast date and amount left are shown. Null if
  /// the bean has no bag.
  final Bag? bag;

  /// The bean has bags, but every one is used up. Shown instead of the
  /// freshness and amount lines.
  final bool allUsedUp;

  /// Grams used up from [bag] by logged shots. Taken off the bag size to show
  /// how much is left.
  final double usedG;

  /// Called when the card is tapped, e.g. to edit the bean.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final source = [
      if (bean.roaster != null) bean.roaster!,
      if (bean.origin != null) bean.origin!,
    ].join(' · ');
    final days = daysSinceRoast(bag?.roastDate, now);
    final left = bag?.leftG(usedG);
    final fraction = bag?.leftFraction(usedG);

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
                    child: Text(bean.name, style: theme.textTheme.titleSmall),
                  ),
                  if (bean.roastLevel != null)
                    Text(bean.roastLevel!.label, style: muted),
                ],
              ),
              if (source.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(source, style: muted),
              ],
              if (allUsedUp)
                Text(
                  'All bags used up',
                  key: const Key('all-used-up'),
                  style: muted,
                )
              else if (days != null)
                Text(roastAgeLabel(days), style: muted),
              if (fraction != null) ...[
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
