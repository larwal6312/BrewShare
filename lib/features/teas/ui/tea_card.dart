import 'package:material_ui/material_ui.dart';

import '../domain/tea.dart';

/// One tea in the library list: its name and type, then where it is from.
class TeaCard extends StatelessWidget {
  const TeaCard({required this.tea, this.onTap, super.key});

  final Tea tea;

  /// Called when the card is tapped, e.g. to open the tea.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final source = [
      if (tea.vendor != null) tea.vendor!,
      if (tea.origin != null) tea.origin!,
      if (tea.harvestYear != null) '${tea.harvestYear}',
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
                    child: Text(tea.name, style: theme.textTheme.titleSmall),
                  ),
                  if (tea.type != null) Text(tea.type!.label, style: muted),
                ],
              ),
              if (source.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(source, style: muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
