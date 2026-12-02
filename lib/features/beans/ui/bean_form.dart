import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/ids/id_provider.dart';
import '../../../core/input/input_parsing.dart';
import '../domain/bag.dart';
import '../domain/bean.dart';
import '../domain/bean_input.dart';
import 'bag_fields.dart';

/// Form for the coffee itself: name, roaster, origin and roast level.
///
/// When adding a new bean ([includeBag]), it also asks for the first bag: the
/// roast date and bag size. Editing a bean covers the coffee only; bags are
/// edited on their own.
///
/// It checks the input, builds a [Bean] (and a [Bag] when [includeBag] is
/// set) and hands them to [onSubmit]. If [onSubmit] throws, the form shows an
/// error and keeps what was typed.
class BeanForm extends ConsumerStatefulWidget {
  const BeanForm({
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
    this.includeBag = false,
    super.key,
  });

  /// The bean being edited, or null to add a new one.
  final Bean? initial;

  /// Also ask for the first bag (roast date and size). For new beans.
  final bool includeBag;

  /// Text on the submit button.
  final String submitLabel;

  /// Stores the bean, and its first bag if [includeBag] is set (otherwise the
  /// bag is null).
  final Future<void> Function(Bean bean, Bag? bag) onSubmit;

  @override
  ConsumerState<BeanForm> createState() => _BeanFormState();
}

class _BeanFormState extends ConsumerState<BeanForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _roaster = TextEditingController(text: widget.initial?.roaster);
  late final _origin = TextEditingController(text: widget.initial?.origin);
  final _amount = TextEditingController();

  late RoastLevel? _level = widget.initial?.roastLevel;
  DateTime? _roastDate;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _roaster, _origin, _amount]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final bean = Bean(
      id: widget.initial?.id ?? ref.read(idGeneratorProvider)(),
      name: _name.text.trim(),
      roaster: trimmedOrNull(_roaster.text),
      origin: trimmedOrNull(_origin.text),
      roastLevel: _level,
    );
    final bag = widget.includeBag
        ? Bag(
            id: ref.read(idGeneratorProvider)(),
            beanId: bean.id,
            addedAt: ref.read(nowProvider)(),
            roastDate: _roastDate,
            sizeG: parseDecimal(_amount.text),
          )
        : null;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.onSubmit(bean, bag);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the bean. Try again.')),
      );
      if (mounted) setState(() => _saving = false);
      return;
    }

    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            key: const Key('name-field'),
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'Guji Natural',
              border: OutlineInputBorder(),
            ),
            validator: validateBeanName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('roaster-field'),
            controller: _roaster,
            decoration: const InputDecoration(
              labelText: 'Roaster',
              border: OutlineInputBorder(),
            ),
            validator: validateBeanText,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('origin-field'),
            controller: _origin,
            decoration: const InputDecoration(
              labelText: 'Origin',
              hintText: 'Ethiopia',
              border: OutlineInputBorder(),
            ),
            validator: validateBeanText,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 24),
          Text('Roast level', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final level in RoastLevel.values)
                ChoiceChip(
                  label: Text(level.label),
                  selected: _level == level,
                  onSelected: (selected) =>
                      setState(() => _level = selected ? level : null),
                ),
            ],
          ),
          if (widget.includeBag) ...[
            const SizedBox(height: 24),
            Text('First bag', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            RoastDateField(
              value: _roastDate,
              onChanged: (d) => setState(() => _roastDate = d),
            ),
            const SizedBox(height: 16),
            BagSizeField(controller: _amount),
          ],
          const SizedBox(height: 24),
          FilledButton(
            key: const Key('save-button'),
            onPressed: _saving ? null : _submit,
            child: Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }
}
