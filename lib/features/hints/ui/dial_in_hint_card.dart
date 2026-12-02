import 'package:material_ui/material_ui.dart';

import '../domain/dial_in_hint.dart';

/// A dial-in suggestion. With [onDismiss] it shows an X to hide it.
class DialInHintCard extends StatelessWidget {
  const DialInHintCard({required this.hint, this.onDismiss, super.key});

  final DialInHint hint;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final also = hint.alsoTryText;
    return Card.outlined(
      key: const Key('dial-in-hint'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 8, onDismiss == null ? 12 : 4, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Icon(
                Icons.lightbulb_outline,
                color: theme.colorScheme.secondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hint.message,
                      key: const Key('hint-message'),
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (also != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        also,
                        key: const Key('hint-also'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (onDismiss != null)
              IconButton(
                key: const Key('hint-dismiss-button'),
                icon: const Icon(Icons.close),
                tooltip: 'Hide hint',
                onPressed: onDismiss,
              ),
          ],
        ),
      ),
    );
  }
}
