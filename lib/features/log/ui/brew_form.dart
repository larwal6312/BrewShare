import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/format/date_format.dart';
import '../../../core/format/number_format.dart';
import '../../../core/ids/id_provider.dart';
import '../../beans/data/bean_providers.dart';
import '../../beans/domain/bag.dart';
import '../../beans/domain/bag_selection.dart';
import '../../beans/domain/bean.dart';
import '../../brews/data/brew_providers.dart';
import '../../brews/domain/bag_share.dart';
import '../../brews/domain/brew.dart';
import '../../brews/domain/brew_details.dart';
import '../../brews/domain/flavor_tag.dart';
import '../../brews/domain/taste.dart';
import '../../hints/data/hint_dismissals.dart';
import '../../hints/ui/dial_in_hint_card.dart';
import '../../../core/input/input_parsing.dart';
import '../data/repeat_request.dart';
import '../data/shot_timer.dart';
import '../domain/brew_input.dart';
import 'flavor_selector.dart';
import 'rating_field.dart';
import 'shot_timer_card.dart';
import 'taste_selector.dart';

/// The espresso shot form, used to log a new shot and to edit an existing one.
///
/// It checks the input, builds an [Brew] and hands it to [onSubmit].
/// If [onSubmit] throws, the form shows an error and keeps what was typed.
class BrewForm extends ConsumerStatefulWidget {
  const BrewForm({
    required this.submitLabel,
    required this.onSubmit,
    this.initial,
    this.resetAfterSubmit = false,
    this.acceptRepeat = false,
    this.showTimer = false,
    this.showHint = false,
    super.key,
  });

  /// The brew being edited, or null to log a new one.
  final Brew? initial;

  /// Text on the submit button.
  final String submitLabel;

  /// Stores the brew.
  final Future<void> Function(Brew brew) onSubmit;

  /// Clear the form after a successful submit (for logging back to back).
  final bool resetAfterSubmit;

  /// Fill the form in when a shot is asked to be repeated (see
  /// [repeatRequestProvider]). For the Log tab.
  final bool acceptRepeat;

  /// Show the shot timer above the form; stopping it fills in the Time field.
  /// For the Log tab.
  final bool showTimer;

  /// Show the dial-in hint for the chosen bean. For the Log tab.
  final bool showHint;

  @override
  ConsumerState<BrewForm> createState() => _BrewFormState();
}

class _BrewFormState extends ConsumerState<BrewForm> {
  final _formKey = GlobalKey<FormState>();
  late final _dose = TextEditingController(
    text: _initialNumber(widget.initial?.doseG),
  );
  late final _yield = TextEditingController(
    text: _initialNumber(widget.initial?.espresso?.yieldG),
  );
  late final _temp = TextEditingController(
    text: _initialNumber(widget.initial?.waterTempC),
  );
  late final _grind = TextEditingController(text: widget.initial?.grindSetting);
  late final _time = TextEditingController(
    text: widget.initial?.espresso?.shotTimeS?.toString(),
  );
  late final _notes = TextEditingController(text: widget.initial?.notes);

  late Taste? _taste = widget.initial?.taste;
  late Set<FlavorTag> _flavors = {...?widget.initial?.flavors};
  late double? _rating = widget.initial?.rating;
  bool _saving = false;

  /// Until the user picks a bean, the form follows its default: the shot's own
  /// bean when editing, the last bean used when logging.
  bool _beanTouched = false;
  String? _chosenBeanId;

  /// The shot being repeated, if this form was filled in from one.
  Brew? _basedOn;

  static final _decimalOnly = FilteringTextInputFormatter.allow(
    RegExp(r'[0-9.,]'),
  );

  static String? _initialNumber(double? v) => v == null ? null : formatInput(v);

  List<TextEditingController> get _controllers => [
    _dose,
    _yield,
    _temp,
    _grind,
    _time,
    _notes,
  ];

  @override
  void initState() {
    super.initState();
    // Keep the ratio preview and the "Was ..." notes in step with the fields.
    for (final c in [_dose, _yield, _temp, _grind, _time]) {
      c.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _refresh() => setState(() {});

  /// The ratio like `1:2.0`, or null until dose and yield make a valid one.
  String? get _ratioText {
    final dose = parseDecimal(_dose.text);
    final out = parseDecimal(_yield.text);
    if (dose == null || out == null) return null;
    final ratio = brewRatio(dose, out);
    return ratio == null ? null : formatRatio(ratio);
  }

  void _reset() {
    _formKey.currentState?.reset();
    for (final c in _controllers) {
      c.clear();
    }
    setState(() {
      _taste = null;
      _flavors = {};
      _rating = null;
      _beanTouched = false;
      _chosenBeanId = null;
      _basedOn = null;
    });
    if (widget.showTimer) ref.read(shotTimerProvider.notifier).reset();
  }

  /// Fills the form in from [source], to make that shot again: its bean, dose,
  /// yield, temperature, grind and time. How it turned out (taste, rating,
  /// notes) is left blank, since that is what the new shot will tell you.
  void _applyRepeat(Brew source) {
    final beans = ref.read(beansProvider).value ?? const <Bean>[];
    _formKey.currentState?.reset();
    _dose.text = formatInput(source.doseG);
    final espresso = source.espresso;
    _yield.text = espresso == null ? '' : formatInput(espresso.yieldG);
    _temp.text = source.waterTempC == null
        ? ''
        : formatInput(source.waterTempC!);
    _grind.text = source.grindSetting ?? '';
    _time.text = espresso?.shotTimeS?.toString() ?? '';
    _notes.clear();
    setState(() {
      _taste = null;
      _flavors = {};
      _rating = null;
      _beanTouched = true;
      // A bean that has since been deleted can't be chosen.
      _chosenBeanId = beans.any((b) => b.id == source.beanId)
          ? source.beanId
          : null;
      _basedOn = source;
    });
  }

  /// What changed from the repeated shot, as the text to show under each field
  /// ("Was 14"). Empty when this isn't a repeat or nothing has changed.
  Map<String, String> _changes(List<Bean> beans, String? beanId) {
    final base = _basedOn;
    if (base == null) return const {};
    String was(Object? v) => v == null ? 'not set' : '$v';
    final baseEspresso = base.espresso;
    final baseBean = beans.where((b) => b.id == base.beanId).firstOrNull;
    final shownBean = beans.where((b) => b.id == beanId).firstOrNull;
    return {
      if (parseDecimal(_dose.text) != base.doseG)
        'dose': formatInput(base.doseG),
      if (parseDecimal(_yield.text) != baseEspresso?.yieldG)
        'yield': was(
          baseEspresso == null ? null : formatInput(baseEspresso.yieldG),
        ),
      if (parseDecimal(_temp.text) != base.waterTempC)
        'temp': was(
          base.waterTempC == null ? null : formatInput(base.waterTempC!),
        ),
      if (trimmedOrNull(_grind.text) != base.grindSetting)
        'grind': was(base.grindSetting),
      if (parseWholeNumber(_time.text) != baseEspresso?.shotTimeS)
        'time': was(baseEspresso?.shotTimeS),
      if (baseBean?.id != shownBean?.id) 'bean': baseBean?.name ?? 'None',
    };
  }

  /// [base] with the "this changed" look when [was] is given: a heavier border
  /// in the accent colour and "Was ..." underneath.
  InputDecoration _marked(InputDecoration base, String? was) {
    if (was == null) return base;
    final accent = Theme.of(context).colorScheme.secondary;
    return base.copyWith(
      helperText: 'Was $was',
      helperStyle: TextStyle(color: accent),
      labelStyle: TextStyle(color: accent),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: accent, width: 2),
      ),
    );
  }

  /// The bean id the form currently stands on, whether or not that bean still
  /// exists.
  String? _currentBeanId() {
    if (_beanTouched) return _chosenBeanId;
    final initial = widget.initial;
    if (initial != null) return initial.beanId;
    return ref.read(lastUsedBeanIdProvider);
  }

  /// How the dose of a shot of [beanId] is split across that bean's bags.
  ///
  /// It comes out of the oldest bag first, and carries on into the next when
  /// that one runs out. Editing a shot without changing its bean or dose keeps
  /// the split it already has; changing either works it out again from
  /// scratch, without counting the shot's own earlier grams.
  ///
  /// The shots and bags are waited for here, not watched by the form, so they
  /// are always loaded when it matters without the form following them.
  Future<List<BagShare>> _sharesFor(String? beanId, double doseG) async {
    if (beanId == null) return const [];
    final initial = widget.initial;
    if (initial != null && initial.beanId == beanId && initial.doseG == doseG) {
      return initial.bagShares;
    }
    // A stream provider only loads while something listens to it, so listen
    // just for as long as it takes to get the first value.
    final listeners = [
      ref.listenManual(bagsProvider, (_, _) {}),
      ref.listenManual(brewsProvider, (_, _) {}),
    ];
    final List<Bag> bags;
    final List<Brew> brews;
    try {
      bags = await ref.read(bagsProvider.future);
      brews = await ref.read(brewsProvider.future);
    } finally {
      for (final listener in listeners) {
        listener.close();
      }
    }
    final used = {...gramsUsedByBag(brews)};
    if (initial != null) {
      for (final share in initial.bagShares) {
        final left = (used[share.bagId] ?? 0) - share.grams;
        used[share.bagId] = left < 0 ? 0 : left;
      }
    }
    return allocateDose(doseG, bags.where((b) => b.beanId == beanId), used);
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final initial = widget.initial;
    final beanId = _currentBeanId();
    final doseG = parseDecimal(_dose.text)!;
    final basedOn = initial?.basedOnBrewId ?? _basedOn?.id;
    final id = initial?.id ?? ref.read(idGeneratorProvider)();
    final brewedAt = initial?.brewedAt ?? ref.read(nowProvider)();
    final yieldG = parseDecimal(_yield.text)!;
    final messenger = ScaffoldMessenger.of(context);

    try {
      final brew = Brew(
        id: id,
        brewedAt: brewedAt,
        doseG: doseG,
        details: EspressoDetails(
          yieldG: yieldG,
          shotTimeS: parseWholeNumber(_time.text),
          // Not on this form yet: keep whatever is stored instead of erasing
          // it.
          pressureBar:
              initial?.espresso?.pressureBar ?? _basedOn?.espresso?.pressureBar,
          preinfusionS:
              initial?.espresso?.preinfusionS ??
              _basedOn?.espresso?.preinfusionS,
        ),
        grindSetting: trimmedOrNull(_grind.text),
        waterTempC: parseDecimal(_temp.text),
        rating: _rating,
        taste: _taste,
        notes: trimmedOrNull(_notes.text),
        // Untouched, an edit keeps the shot's bean even if that bean has since
        // been deleted.
        beanId: beanId,
        bagShares: await _sharesFor(beanId, doseG),
        basedOnBrewId: basedOn,
        // In list order, so the same choice is always saved the same way.
        flavors: [
          for (final tag in FlavorTag.values)
            if (_flavors.contains(tag)) tag,
        ],
      );
      await widget.onSubmit(brew);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the brew. Try again.')),
      );
      if (mounted) setState(() => _saving = false);
      return;
    }

    if (!mounted) return;
    if (widget.resetAfterSubmit) _reset();
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final beans = ref.watch(beansProvider).value ?? const <Bean>[];
    // Watched so the bags are loaded early; saving splits the dose across
    // them. (Not the shots too: the app has them loaded already, and watching
    // them here upsets Riverpod when this screen is covered and uncovered.)
    ref.watch(bagsProvider);
    // Called here too, so the form rebuilds once the last-used bean is known.
    final beanId = _beanTouched
        ? _chosenBeanId
        : (widget.initial != null
              ? widget.initial!.beanId
              : ref.watch(lastUsedBeanIdProvider));
    if (widget.acceptRepeat) {
      ref.listen(repeatRequestProvider, (_, request) {
        if (request == null) return;
        _applyRepeat(request);
        ref.read(repeatRequestProvider.notifier).clear();
      });
    }
    if (widget.showTimer) {
      ref.listen(shotTimerProvider, (_, timer) {
        // A stopped shot's time goes into the field (whole seconds).
        final seconds = timer.elapsed?.inSeconds;
        if (seconds != null && seconds > 0) _time.text = '$seconds';
      });
    }
    final hint = widget.showHint && beanId != null
        ? ref.watch(dialInHintProvider(beanId))
        : null;
    final changes = _changes(beans, beanId);
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (widget.showTimer) ...[
            const ShotTimerCard(),
            const SizedBox(height: 16),
          ],
          if (hint != null) ...[
            DialInHintCard(
              hint: hint,
              onDismiss: () => ref
                  .read(hintDismissalsProvider.notifier)
                  .dismiss(beanId!, hint.forBrewId),
            ),
            const SizedBox(height: 16),
          ],
          if (_basedOn != null) ...[
            _repeatBanner(theme, _basedOn!),
            const SizedBox(height: 16),
          ],
          _beanField(theme, beans, beanId, changes['bean']),
          const SizedBox(height: 16),
          _row([
            _numberField(
              key: const Key('dose-field'),
              controller: _dose,
              label: 'Dose',
              suffix: 'g',
              hint: '18',
              validator: validateDose,
              was: changes['dose'],
            ),
            _numberField(
              key: const Key('yield-field'),
              controller: _yield,
              label: 'Yield',
              suffix: 'g',
              hint: '36',
              validator: validateYield,
              was: changes['yield'],
            ),
            _ratioBox(theme),
          ]),
          const SizedBox(height: 16),
          _row([
            _numberField(
              key: const Key('temp-field'),
              controller: _temp,
              label: 'Temp',
              suffix: '°C',
              hint: '93',
              validator: validateTemperature,
              was: changes['temp'],
            ),
            TextFormField(
              key: const Key('grind-field'),
              controller: _grind,
              decoration: _marked(
                const InputDecoration(
                  labelText: 'Grind',
                  border: OutlineInputBorder(),
                ),
                changes['grind'],
              ),
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              textInputAction: TextInputAction.next,
            ),
            TextFormField(
              key: const Key('time-field'),
              controller: _time,
              decoration: _marked(
                const InputDecoration(
                  labelText: 'Time',
                  suffixText: 's',
                  hintText: '28',
                  border: OutlineInputBorder(),
                ),
                changes['time'],
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: validateShotTime,
              textInputAction: TextInputAction.next,
            ),
          ]),
          const SizedBox(height: 24),
          Text('How did it taste?', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          TasteSelector(
            value: _taste,
            onChanged: (t) => setState(() => _taste = t),
          ),
          FlavorSelector(
            value: _flavors,
            onChanged: (tags) => setState(() => _flavors = tags),
          ),
          const SizedBox(height: 8),
          RatingField(
            value: _rating,
            onChanged: (r) => setState(() => _rating = r),
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('notes-field'),
            controller: _notes,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            minLines: 2,
            maxLines: 4,
            inputFormatters: [LengthLimitingTextInputFormatter(500)],
            textCapitalization: TextCapitalization.sentences,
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

  Widget _repeatBanner(ThemeData theme, Brew source) {
    return Card.outlined(
      key: const Key('repeat-banner'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          children: [
            Icon(Icons.repeat, color: theme.colorScheme.secondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Repeating your brew from ${formatDateTime(source.brewedAt)}. '
                'Change what you want to try.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
            TextButton(
              key: const Key('start-fresh-button'),
              onPressed: _reset,
              child: const Text('Start fresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _beanField(
    ThemeData theme,
    List<Bean> beans,
    String? beanId,
    String? was,
  ) {
    if (beans.isEmpty) {
      return InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Bean',
          border: OutlineInputBorder(),
        ),
        child: Text(
          'No beans yet. Add one in the Beans tab.',
          key: const Key('no-beans-note'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    // A bean that no longer exists can't be shown in the list, so it reads as
    // "None" (the link itself is kept; see _currentBeanId).
    final shown = beans.any((b) => b.id == beanId) ? beanId : null;
    return InputDecorator(
      decoration: _marked(
        const InputDecoration(labelText: 'Bean', border: OutlineInputBorder()),
        was,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          key: const Key('bean-field'),
          isExpanded: true,
          isDense: true,
          value: shown,
          items: [
            const DropdownMenuItem<String?>(child: Text('None')),
            for (final bean in beans)
              DropdownMenuItem<String?>(
                value: bean.id,
                child: Text(bean.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => setState(() {
            _beanTouched = true;
            _chosenBeanId = id;
          }),
        ),
      ),
    );
  }

  Widget _row(List<Widget> children) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(width: 12),
        Expanded(child: children[i]),
      ],
    ],
  );

  Widget _numberField({
    required Key key,
    required TextEditingController controller,
    required String label,
    required String suffix,
    required String hint,
    required FormFieldValidator<String> validator,
    String? was,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      decoration: _marked(
        InputDecoration(
          labelText: label,
          suffixText: suffix,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
        was,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [_decimalOnly],
      validator: validator,
      textInputAction: TextInputAction.next,
    );
  }

  Widget _ratioBox(ThemeData theme) {
    final ratio = _ratioText;
    return InputDecorator(
      // Empty: the label sits inside like the other fields, then floats up
      // once there is a ratio to show.
      isEmpty: ratio == null,
      decoration: const InputDecoration(
        labelText: 'Ratio',
        border: OutlineInputBorder(),
      ),
      child: Text(
        ratio ?? '',
        key: const Key('ratio-text'),
        style: theme.textTheme.bodyLarge,
      ),
    );
  }
}
