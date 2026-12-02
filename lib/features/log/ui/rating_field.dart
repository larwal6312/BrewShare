import 'package:material_ui/material_ui.dart';

import '../../../core/format/number_format.dart';

/// Rating from 1 to 10 in half points. Starts as "Not rated" until the slider
/// is moved, and can be cleared again.
class RatingField extends StatelessWidget {
  const RatingField({required this.value, required this.onChanged, super.key});

  final double? value;
  final ValueChanged<double?> onChanged;

  static const _min = 1.0;
  static const _max = 10.0;
  static const _divisions = 18;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rating = value;
    final summary = rating == null
        ? 'Not rated'
        : '${formatNumber(rating)} / 10';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Fixed height so the Clear button appearing doesn't move the form.
        SizedBox(
          height: kMinInteractiveDimension,
          child: Row(
            children: [
              Text('Rating', style: theme.textTheme.titleSmall),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  summary,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (rating != null)
                TextButton(
                  onPressed: () => onChanged(null),
                  child: const Text('Clear'),
                ),
            ],
          ),
        ),
        Opacity(
          opacity: rating == null ? 0.45 : 1,
          child: Slider(
            value: rating ?? 5.5,
            min: _min,
            max: _max,
            divisions: _divisions,
            label: rating == null ? null : formatNumber(rating),
            semanticFormatterCallback: (v) =>
                'Rated ${formatNumber(v)} out of 10',
            onChanged: onChanged,
            // Touching the resting thumb doesn't change the value, so
            // onChanged wouldn't fire. Commit the shown value on touch.
            onChangeStart: (v) {
              if (rating == null) onChanged(v);
            },
          ),
        ),
      ],
    );
  }
}
