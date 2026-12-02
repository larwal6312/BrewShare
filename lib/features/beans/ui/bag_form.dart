import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/format/number_format.dart';
import '../../../core/ids/id_provider.dart';
import '../../../core/input/input_parsing.dart';
import '../domain/bag.dart';
import 'bag_fields.dart';

/// Form for one bag of a bean: its roast date and size.
///
/// Used to add a new bag when you buy more, and to edit an existing one. It
/// builds a [Bag] and hands it to [onSubmit]. If [onSubmit] throws, the form
/// shows an error and keeps what was typed.
class BagForm extends ConsumerStatefulWidget {
  const BagForm({
    required this.beanId,
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
    super.key,
  });

  /// The bean the bag belongs to.
  final String beanId;

  /// The bag being edited, or null to add a new one.
  final Bag? initial;

  /// Text on the submit button.
  final String submitLabel;

  /// Stores the bag.
  final Future<void> Function(Bag bag) onSubmit;

  @override
  ConsumerState<BagForm> createState() => _BagFormState();
}

class _BagFormState extends ConsumerState<BagForm> {
  final _formKey = GlobalKey<FormState>();
  late final _size = TextEditingController(
    text: widget.initial?.sizeG == null
        ? null
        : formatInput(widget.initial!.sizeG!),
  );
  late DateTime? _roastDate = widget.initial?.roastDate;
  bool _saving = false;

  @override
  void dispose() {
    _size.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final initial = widget.initial;
    final bag = Bag(
      id: initial?.id ?? ref.read(idGeneratorProvider)(),
      beanId: widget.beanId,
      addedAt: initial?.addedAt ?? ref.read(nowProvider)(),
      roastDate: _roastDate,
      sizeG: parseDecimal(_size.text),
    );

    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.onSubmit(bag);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the bag. Try again.')),
      );
      if (mounted) setState(() => _saving = false);
      return;
    }

    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          RoastDateField(
            value: _roastDate,
            onChanged: (d) => setState(() => _roastDate = d),
          ),
          const SizedBox(height: 16),
          BagSizeField(controller: _size),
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
