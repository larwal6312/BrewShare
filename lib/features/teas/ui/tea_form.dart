import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/ids/id_provider.dart';
import '../../../core/input/input_parsing.dart';
import '../domain/tea.dart';
import '../domain/tea_input.dart';

/// Form for a tea: name, type, vendor, origin and harvest year.
///
/// It checks the input, builds a [Tea] (keeping [initial]'s id when editing,
/// or making a new one) and hands it to [onSubmit]. If [onSubmit] throws, the
/// form shows an error and keeps what was typed.
class TeaForm extends ConsumerStatefulWidget {
  const TeaForm({
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
    super.key,
  });

  /// The tea being edited, or null to add a new one.
  final Tea? initial;

  /// Text on the submit button.
  final String submitLabel;

  /// Stores the tea.
  final Future<void> Function(Tea tea) onSubmit;

  @override
  ConsumerState<TeaForm> createState() => _TeaFormState();
}

class _TeaFormState extends ConsumerState<TeaForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _vendor = TextEditingController(text: widget.initial?.vendor);
  late final _origin = TextEditingController(text: widget.initial?.origin);
  late final _year = TextEditingController(
    text: widget.initial?.harvestYear?.toString(),
  );

  late TeaType? _type = widget.initial?.type;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _vendor, _origin, _year]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final tea = Tea(
      id: widget.initial?.id ?? ref.read(idGeneratorProvider)(),
      name: _name.text.trim(),
      type: _type,
      vendor: trimmedOrNull(_vendor.text),
      origin: trimmedOrNull(_origin.text),
      harvestYear: parseWholeNumber(_year.text),
    );

    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.onSubmit(tea);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the tea. Try again.')),
      );
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final thisYear = ref.watch(nowProvider)().year;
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
              hintText: 'Da Hong Pao',
              border: OutlineInputBorder(),
            ),
            validator: validateTeaName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 24),
          Text('Type', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final type in TeaType.values)
                ChoiceChip(
                  key: Key('type-${type.name}'),
                  label: Text(type.label),
                  selected: _type == type,
                  onSelected: (selected) =>
                      setState(() => _type = selected ? type : null),
                ),
            ],
          ),
          const SizedBox(height: 24),
          TextFormField(
            key: const Key('vendor-field'),
            controller: _vendor,
            decoration: const InputDecoration(
              labelText: 'Vendor',
              border: OutlineInputBorder(),
            ),
            validator: validateTeaText,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('origin-field'),
            controller: _origin,
            decoration: const InputDecoration(
              labelText: 'Origin',
              hintText: 'Wuyi, China',
              border: OutlineInputBorder(),
            ),
            validator: validateTeaText,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('year-field'),
            controller: _year,
            decoration: const InputDecoration(
              labelText: 'Harvest year',
              hintText: '2025',
              border: OutlineInputBorder(),
            ),
            validator: (text) => validateHarvestYear(text, thisYear: thisYear),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.done,
          ),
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
