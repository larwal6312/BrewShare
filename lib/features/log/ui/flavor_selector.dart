import 'package:material_ui/material_ui.dart';

import '../../brews/domain/brew_method.dart';
import '../../brews/domain/flavor_tag.dart';

/// Pick what you tasted: the tags for the drink ([kind]) as chips in groups,
/// in a collapsible section. Tap a chip again to remove it. The section
/// starts open when something is already chosen (when editing a brew).
class FlavorSelector extends StatelessWidget {
  const FlavorSelector({
    required this.kind,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Coffee or tea: decides which tags are offered, and in which groups.
  final DrinkKind kind;

  final Set<FlavorTag> value;
  final ValueChanged<Set<FlavorTag>> onChanged;

  /// The chosen tags in the order they are shown, e.g. "Citrus, Honey". A
  /// chosen tag this drink doesn't offer still counts, at the end.
  String get _summary {
    final offered = flavorTagsFor(kind);
    return [
      for (final tag in offered)
        if (value.contains(tag)) tag.label,
      for (final tag in FlavorTag.values)
        if (value.contains(tag) && !offered.contains(tag)) tag.label,
    ].join(', ');
  }

  void _toggle(FlavorTag tag, bool selected) {
    final next = {...value};
    selected ? next.add(tag) : next.remove(tag);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExpansionTile(
      key: const Key('flavors-tile'),
      initiallyExpanded: value.isNotEmpty,
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text('Flavors', style: theme.textTheme.titleSmall),
      subtitle: Text(
        value.isEmpty ? 'Optional' : _summary,
        key: const Key('flavors-summary'),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: group, value: tags) in flavorGroupsFor(
          kind,
        ).entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              group.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final tag in tags)
                FilterChip(
                  key: Key('flavor-${tag.name}'),
                  label: Text(tag.label),
                  selected: value.contains(tag),
                  onSelected: (on) => _toggle(tag, on),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
