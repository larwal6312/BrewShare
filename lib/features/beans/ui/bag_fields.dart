import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/format/date_format.dart';
import '../domain/bean_input.dart';

/// Pick a roast date, or clear it. Shared by every form that asks for a bag.
///
/// Dates in the future can't be chosen: beans can't have been roasted yet.
class RoastDateField extends ConsumerWidget {
  const RoastDateField({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final now = ref.read(nowProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? today,
      firstDate: DateTime(2000),
      lastDate: today,
      helpText: 'Roast date',
    );
    if (picked != null) {
      onChanged(DateTime(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final date = value;
    return InkWell(
      key: const Key('roast-date-field'),
      onTap: () => _pick(context, ref),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Roast date',
          border: const OutlineInputBorder(),
          suffixIcon: date == null
              ? const Icon(Icons.calendar_today_outlined)
              : IconButton(
                  key: const Key('clear-date-button'),
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear roast date',
                  onPressed: () => onChanged(null),
                ),
        ),
        child: Text(
          date == null ? 'Not set' : formatDate(date),
          key: const Key('roast-date-text'),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: date == null ? theme.colorScheme.onSurfaceVariant : null,
          ),
        ),
      ),
    );
  }
}

/// The size of a bag in grams, optional, 1 to 5000.
class BagSizeField extends StatelessWidget {
  const BagSizeField({required this.controller, super.key});

  final TextEditingController controller;

  static final _decimalOnly = FilteringTextInputFormatter.allow(
    RegExp(r'[0-9.,]'),
  );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: const Key('amount-field'),
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Bag size',
        suffixText: 'g',
        hintText: '250',
        border: OutlineInputBorder(),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [_decimalOnly],
      validator: validateBagSize,
    );
  }
}
