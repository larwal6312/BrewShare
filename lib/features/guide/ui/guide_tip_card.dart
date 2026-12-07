import 'package:material_ui/material_ui.dart';

/// A one-time tip: an icon, a line of advice, and a "Got it" to put it away.
class GuideTipCard extends StatelessWidget {
  const GuideTipCard({
    required this.message,
    required this.onDismiss,
    this.icon = Icons.lightbulb_outline,
    super.key,
  });

  final String message;
  final VoidCallback onDismiss;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.secondary),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: theme.textTheme.bodyMedium)),
            TextButton(
              key: const Key('guide-tip-dismiss'),
              onPressed: onDismiss,
              child: const Text('Got it'),
            ),
          ],
        ),
      ),
    );
  }
}
