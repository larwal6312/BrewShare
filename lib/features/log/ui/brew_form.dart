import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show setEquals;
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
import '../../brews/domain/addition_text.dart';
import '../../brews/domain/bag_share.dart';
import '../../brews/domain/brew.dart';
import '../../brews/domain/brew_details.dart';
import '../../brews/domain/brew_method.dart';
import '../../brews/domain/flavor_tag.dart';
import '../../brews/domain/taste.dart';
import '../../hints/data/hint_dismissals.dart';
import '../../teas/data/tea_providers.dart';
import '../../teas/domain/tea.dart';
import '../../hints/ui/dial_in_hint_card.dart';
import '../../../core/input/input_parsing.dart';
import '../data/repeat_request.dart';
import '../data/shot_timer.dart';
import '../data/steep_timer.dart';
import '../domain/brew_input.dart';
import '../domain/pour_over_phase.dart';
import '../domain/steep_target.dart';
import 'flavor_selector.dart';
import 'method_selector.dart';
import 'pour_over_timer_card.dart';
import 'rating_field.dart';
import 'shot_timer_card.dart';
import 'steep_timer_card.dart';
import 'taste_selector.dart';

/// The brew form, used to log a new brew and to edit an existing one.
///
/// A row of method chips at the top picks the method. The shared fields (dose,
/// temperature, taste, rating, notes) stay put; the method's own fields sit in
/// the middle and change with it. Coffee methods pick a bean and a grind; tea
/// picks a tea instead, and has no grind.
///
/// It checks the input, builds a [Brew] and hands it to [onSubmit].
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

  /// Show the method's timer above the form: the shot timer for espresso, the
  /// bloom timer for pour-over. Stopping it fills in the Time field. For the
  /// Log tab.
  final bool showTimer;

  /// Show the dial-in hint for the chosen bean (espresso only). For the Log
  /// tab.
  final bool showHint;

  @override
  ConsumerState<BrewForm> createState() => _BrewFormState();
}

class _BrewFormState extends ConsumerState<BrewForm> {
  final _formKey = GlobalKey<FormState>();

  /// Brought back to the top when the form clears, so the next brew starts at
  /// the method chips and timer, not down at the Save button.
  final _scroll = ScrollController();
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

  // Pour-over, drip, French press and AeroPress. Kept while espresso is shown,
  // so switching back and forth loses nothing. Water and total time are shared
  // by them, since all are coffee in grams of water and a time in seconds.
  late final _water = TextEditingController(
    text: _initialNumber(
      widget.initial?.pourOver?.waterG ??
          widget.initial?.drip?.waterG ??
          widget.initial?.frenchPress?.waterG ??
          widget.initial?.aeroPress?.waterG ??
          widget.initial?.coldBrew?.waterG,
    ),
  );
  late final _bloomWater = TextEditingController(
    text: _initialNumber(widget.initial?.pourOver?.bloomWaterG),
  );
  late final _bloomTime = TextEditingController(
    text: widget.initial?.pourOver?.bloomS?.toString(),
  );
  late final _pours = TextEditingController(
    text: widget.initial?.pourOver?.pours?.toString(),
  );
  late final _totalTime = TextEditingController(
    text:
        (widget.initial?.pourOver?.totalTimeS ??
                widget.initial?.drip?.brewTimeS ??
                widget.initial?.frenchPress?.steepS ??
                widget.initial?.aeroPress?.brewTimeS)
            ?.toString(),
  );

  // AeroPress only: brewed upside down.
  late bool _inverted = widget.initial?.aeroPress?.inverted ?? false;

  // Cold brew only. The steep is typed in hours and stored in seconds, in the
  // shared time column; water is the shared water field.
  late final _steepHours = TextEditingController(
    text: _hoursText(widget.initial?.coldBrew?.steepS),
  );
  late final _dilution = TextEditingController(
    text: _initialNumber(widget.initial?.coldBrew?.dilutionG),
  );
  late bool _concentrate = widget.initial?.coldBrew?.concentrate ?? false;

  // Drip only.
  late final _machine = TextEditingController(
    text: widget.initial?.drip?.machine,
  );

  /// Until the user types in the Machine field, a new brew follows the last
  /// machine used (see [lastDripMachineProvider]). An edit keeps its own.
  bool _machineTouched = false;

  // Tea only, kept the same way. Tea water has its own field: it is in ml and
  // checked differently from pour-over water.
  late final _teaWater = TextEditingController(
    text: _initialNumber(widget.initial?.tea?.waterG),
  );
  late final _steep = TextEditingController(
    text: widget.initial?.tea?.steepS?.toString(),
  );
  late Vessel? _vessel = widget.initial?.tea?.vessel;
  late Set<TeaAddition> _additions = {...?widget.initial?.tea?.additions};

  /// Until the user picks a tea, the form follows its default: the brew's own
  /// tea when editing, the last tea used when logging.
  bool _teaTouched = false;
  String? _chosenTeaId;

  /// The method picked on the chips. Until one is picked, the form follows
  /// its default: the brew's own method when editing, the last method used
  /// when logging.
  BrewMethod? _chosenMethod;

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

  /// Seconds as the hours typed into the cold brew Steep field, like `12` or
  /// `18.5`. Null when there is no time.
  static String? _hoursText(int? seconds) =>
      seconds == null ? null : formatInput(seconds / 3600);

  /// What was typed into the Steep field as seconds, or null when blank.
  int? _steepSeconds() {
    final hours = parseDecimal(_steepHours.text);
    return hours == null ? null : (hours * 3600).round();
  }

  List<TextEditingController> get _controllers => [
    _dose,
    _yield,
    _temp,
    _grind,
    _time,
    _notes,
    _water,
    _bloomWater,
    _bloomTime,
    _pours,
    _totalTime,
    _teaWater,
    _steep,
    _machine,
    _steepHours,
    _dilution,
  ];

  @override
  void initState() {
    super.initState();
    // Keep the ratio preview and the "Was ..." notes in step with the fields.
    // Every field but notes, which has no ratio or "Was ..." to update.
    for (final c in _controllers) {
      if (c != _notes) c.addListener(_refresh);
    }
    if (widget.initial == null) {
      ref.listenManual(
        lastDripMachineProvider,
        (_, machine) => _suggestMachine(machine),
        fireImmediately: true,
      );
    }
  }

  /// Puts [machine] in the Machine field unless the user has typed there.
  void _suggestMachine(String? machine) {
    if (_machineTouched) return;
    _machine.text = machine ?? '';
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  /// The ratio like `1:2.0`, or null until the dose and the method's other
  /// amount (yield for espresso, water for pour-over and tea) make a valid
  /// one.
  String? _ratioText(BrewMethod method) {
    final dose = parseDecimal(_dose.text);
    final other = parseDecimal(switch (method) {
      BrewMethod.espresso => _yield.text,
      BrewMethod.pourOver => _water.text,
      BrewMethod.tea => _teaWater.text,
      // Not on the form until gongfu step 13.
      BrewMethod.gongfu => '',
      BrewMethod.drip ||
      BrewMethod.frenchPress ||
      BrewMethod.aeroPress ||
      BrewMethod.coldBrew => _water.text,
    });
    if (dose == null || other == null) return null;
    final ratio = brewRatio(dose, other);
    return ratio == null ? null : formatRatio(ratio);
  }

  /// The method the form currently stands on.
  BrewMethod _currentMethod() =>
      _chosenMethod ??
      widget.initial?.method ??
      ref.read(lastUsedMethodProvider);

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
      _vessel = null;
      _inverted = false;
      _concentrate = false;
      _additions = {};
      _teaTouched = false;
      _chosenTeaId = null;
      _basedOn = null;
      _machineTouched = false;
    });
    // The next brew is most likely on the same machine.
    _suggestMachine(ref.read(lastDripMachineProvider));
    if (widget.showTimer) {
      ref.read(shotTimerProvider.notifier).reset();
      ref.read(pourOverTimerProvider.notifier).reset();
      ref.read(steepTimerProvider.notifier).reset();
      ref.read(brewTimerProvider.notifier).reset();
    }
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Fills the form in from [source], to make that brew again: its method,
  /// bean, dose, temperature, grind and the method's own values. How it turned
  /// out (taste, rating, notes) is left blank, since that is what the new brew
  /// will tell you. The other method's fields are cleared.
  void _applyRepeat(Brew source) {
    final beans = ref.read(beansProvider).value ?? const <Bean>[];
    final teas = ref.read(teasProvider).value ?? const <Tea>[];
    String number(double? v) => v == null ? '' : formatInput(v);
    _formKey.currentState?.reset();
    _dose.text = formatInput(source.doseG);
    final espresso = source.espresso;
    _yield.text = number(espresso?.yieldG);
    _time.text = espresso?.shotTimeS?.toString() ?? '';
    final pourOver = source.pourOver;
    final drip = source.drip;
    final frenchPress = source.frenchPress;
    final aeroPress = source.aeroPress;
    final coldBrew = source.coldBrew;
    _water.text = number(
      pourOver?.waterG ??
          drip?.waterG ??
          frenchPress?.waterG ??
          aeroPress?.waterG ??
          coldBrew?.waterG,
    );
    _steepHours.text = _hoursText(coldBrew?.steepS) ?? '';
    _dilution.text = number(coldBrew?.dilutionG);
    _bloomWater.text = number(pourOver?.bloomWaterG);
    _bloomTime.text = pourOver?.bloomS?.toString() ?? '';
    _pours.text = pourOver?.pours?.toString() ?? '';
    _totalTime.text =
        (pourOver?.totalTimeS ??
                drip?.brewTimeS ??
                frenchPress?.steepS ??
                aeroPress?.brewTimeS)
            ?.toString() ??
        '';
    // The repeated brew's machine, not the newest one: set before the text so
    // a late suggestion can't replace it.
    _machineTouched = true;
    _machine.text = drip?.machine ?? '';
    final tea = source.tea;
    _teaWater.text = number(tea?.waterG);
    _steep.text = tea?.steepS?.toString() ?? '';
    _temp.text = number(source.waterTempC);
    _grind.text = source.grindSetting ?? '';
    _notes.clear();
    setState(() {
      _chosenMethod = source.method;
      _taste = null;
      _flavors = {};
      _rating = null;
      _beanTouched = true;
      // A bean that has since been deleted can't be chosen.
      _chosenBeanId = beans.any((b) => b.id == source.beanId)
          ? source.beanId
          : null;
      _vessel = tea?.vessel;
      _inverted = aeroPress?.inverted ?? false;
      _concentrate = coldBrew?.concentrate ?? false;
      _additions = {...?tea?.additions};
      _teaTouched = true;
      _chosenTeaId = teas.any((t) => t.id == source.teaId)
          ? source.teaId
          : null;
      _basedOn = source;
    });
  }

  /// What changed from the repeated brew, as the text to show under each field
  /// ("Was 14"). Empty when this isn't a repeat or nothing has changed.
  Map<String, String> _changes(
    List<Bean> beans,
    String? beanId,
    List<Tea> teas,
    String? teaId,
  ) {
    final base = _basedOn;
    if (base == null) return const {};
    String was(Object? v) => v == null ? 'not set' : '$v';
    String wasNumber(double? v) => was(v == null ? null : formatInput(v));
    final baseEspresso = base.espresso;
    final basePourOver = base.pourOver;
    final baseDrip = base.drip;
    final baseFrenchPress = base.frenchPress;
    final baseAeroPress = base.aeroPress;
    final baseColdBrew = base.coldBrew;
    // Water and time sit in the same fields for every method that has them.
    final baseWater =
        basePourOver?.waterG ??
        baseDrip?.waterG ??
        baseFrenchPress?.waterG ??
        baseAeroPress?.waterG ??
        baseColdBrew?.waterG;
    final baseTotalTime =
        basePourOver?.totalTimeS ??
        baseDrip?.brewTimeS ??
        baseFrenchPress?.steepS ??
        baseAeroPress?.brewTimeS;
    final baseTea = base.tea;
    final baseTeaItem = teas.where((t) => t.id == base.teaId).firstOrNull;
    final shownTea = teas.where((t) => t.id == teaId).firstOrNull;
    final baseAdditions = baseTea?.additions ?? const <TeaAddition>[];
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
      if (parseDecimal(_water.text) != baseWater) 'water': wasNumber(baseWater),
      if (parseWholeNumber(_totalTime.text) != baseTotalTime)
        'totalTime': was(baseTotalTime),
      if (_steepSeconds() != baseColdBrew?.steepS)
        'steepHours': baseColdBrew?.steepS == null
            ? 'not set'
            : formatHours(baseColdBrew!.steepS!),
      if (baseColdBrew != null && _concentrate != baseColdBrew.concentrate)
        'concentrate': baseColdBrew.concentrate
            ? 'Concentrate'
            : 'Ready to drink',
      if (parseDecimal(_dilution.text) != baseColdBrew?.dilutionG)
        'dilution': wasNumber(baseColdBrew?.dilutionG),
      if (baseAeroPress != null && _inverted != baseAeroPress.inverted)
        'inverted': baseAeroPress.inverted ? 'Inverted' : 'Standard',
      if (trimmedOrNull(_machine.text) != baseDrip?.machine)
        'machine': was(baseDrip?.machine),
      if (parseDecimal(_bloomWater.text) != basePourOver?.bloomWaterG)
        'bloomWater': wasNumber(basePourOver?.bloomWaterG),
      if (parseWholeNumber(_bloomTime.text) != basePourOver?.bloomS)
        'bloomTime': was(basePourOver?.bloomS),
      if (parseWholeNumber(_pours.text) != basePourOver?.pours)
        'pours': was(basePourOver?.pours),
      if (baseBean?.id != shownBean?.id) 'bean': baseBean?.name ?? 'None',
      if (parseDecimal(_teaWater.text) != baseTea?.waterG)
        'teaWater': wasNumber(baseTea?.waterG),
      if (parseWholeNumber(_steep.text) != baseTea?.steepS)
        'steep': was(baseTea?.steepS),
      if (_vessel != baseTea?.vessel)
        'vessel': baseTea?.vessel?.label ?? 'None',
      if (!setEquals(_additions, baseAdditions.toSet()))
        'additions': baseAdditions.isEmpty
            ? 'nothing'
            : additionsList(baseAdditions),
      if (baseTeaItem?.id != shownTea?.id) 'tea': baseTeaItem?.name ?? 'None',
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

  /// The tea id the form currently stands on, whether or not that tea still
  /// exists.
  String? _currentTeaId() {
    if (_teaTouched) return _chosenTeaId;
    final initial = widget.initial;
    if (initial != null) return initial.teaId;
    return ref.read(lastUsedTeaIdProvider);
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
    final method = _currentMethod();
    final isTea = method.kind == DrinkKind.tea;
    // A brew is coffee or tea: it keeps the bean or the tea, not both.
    final beanId = isTea ? null : _currentBeanId();
    final doseG = parseDecimal(_dose.text)!;
    final basedOn = initial?.basedOnBrewId ?? _basedOn?.id;
    final id = initial?.id ?? ref.read(idGeneratorProvider)();
    final brewedAt = initial?.brewedAt ?? ref.read(nowProvider)();
    final messenger = ScaffoldMessenger.of(context);
    final offeredFlavors = flavorTagsFor(method.kind);

    try {
      final brew = Brew(
        id: id,
        brewedAt: brewedAt,
        doseG: doseG,
        // Only the chosen method's fields are saved; the other method's are
        // left behind.
        details: switch (method) {
          BrewMethod.espresso => EspressoDetails(
            yieldG: parseDecimal(_yield.text)!,
            shotTimeS: parseWholeNumber(_time.text),
            // Not on this form yet: keep whatever is stored instead of
            // erasing it.
            pressureBar:
                initial?.espresso?.pressureBar ??
                _basedOn?.espresso?.pressureBar,
            preinfusionS:
                initial?.espresso?.preinfusionS ??
                _basedOn?.espresso?.preinfusionS,
          ),
          BrewMethod.pourOver => PourOverDetails(
            waterG: parseDecimal(_water.text)!,
            bloomWaterG: parseDecimal(_bloomWater.text),
            bloomS: parseWholeNumber(_bloomTime.text),
            pours: parseWholeNumber(_pours.text),
            totalTimeS: parseWholeNumber(_totalTime.text),
          ),
          BrewMethod.tea => TeaDetails(
            waterG: parseDecimal(_teaWater.text)!,
            steepS: parseWholeNumber(_steep.text),
            vessel: _vessel,
            // In list order, like the flavors.
            additions: [
              for (final a in TeaAddition.values)
                if (_additions.contains(a)) a,
            ],
          ),
          // Gongfu has no chip and no fields until gongfu step 13, so the
          // form never stands on it.
          BrewMethod.gongfu => throw UnsupportedError(
            'Gongfu sessions cannot be logged yet',
          ),
          BrewMethod.drip => DripDetails(
            waterG: parseDecimal(_water.text)!,
            brewTimeS: parseWholeNumber(_totalTime.text),
            machine: trimmedOrNull(_machine.text),
          ),
          BrewMethod.frenchPress => FrenchPressDetails(
            waterG: parseDecimal(_water.text)!,
            steepS: parseWholeNumber(_totalTime.text),
          ),
          BrewMethod.aeroPress => AeroPressDetails(
            waterG: parseDecimal(_water.text)!,
            brewTimeS: parseWholeNumber(_totalTime.text),
            inverted: _inverted,
          ),
          BrewMethod.coldBrew => ColdBrewDetails(
            waterG: parseDecimal(_water.text)!,
            steepS: _steepSeconds(),
            concentrate: _concentrate,
            // A dilution only goes with a concentrate.
            dilutionG: _concentrate ? parseDecimal(_dilution.text) : null,
          ),
        },
        // Tea has no grind field, so nothing typed for coffee is kept.
        grindSetting: isTea ? null : trimmedOrNull(_grind.text),
        // Cold brew has no temperature field, so nothing typed for another
        // method is kept.
        waterTempC: method == BrewMethod.coldBrew
            ? null
            : parseDecimal(_temp.text),
        rating: _rating,
        // Only what this drink offers: a taste or flavor picked before
        // switching between coffee and tea is left behind.
        taste: Taste.forDrink(method.kind).contains(_taste) ? _taste : null,
        notes: trimmedOrNull(_notes.text),
        // Untouched, an edit keeps the shot's bean even if that bean has since
        // been deleted.
        beanId: beanId,
        teaId: isTea ? _currentTeaId() : null,
        bagShares: await _sharesFor(beanId, doseG),
        basedOnBrewId: basedOn,
        // In list order, so the same choice is always saved the same way.
        flavors: [
          for (final tag in FlavorTag.values)
            if (_flavors.contains(tag) && offeredFlavors.contains(tag)) tag,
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
    // Called here too, so the form rebuilds once the last method is known.
    final BrewMethod method =
        _chosenMethod ??
        widget.initial?.method ??
        ref.watch(lastUsedMethodProvider);
    final espresso = method == BrewMethod.espresso;
    final isTea = method.kind == DrinkKind.tea;
    // Watched even for coffee, so a repeated tea finds its tea in the list.
    final teas = ref.watch(teasProvider).value ?? const <Tea>[];
    final teaId = !isTea
        ? null
        : _teaTouched
        ? _chosenTeaId
        : (widget.initial != null
              ? widget.initial!.teaId
              : ref.watch(lastUsedTeaIdProvider));
    // The flavors this drink offers. Ones picked for the other drink are
    // kept aside (and not saved), so switching back brings them back.
    final offeredFlavors = flavorTagsFor(method.kind).toSet();
    if (widget.showTimer) {
      ref.listen(shotTimerProvider, (_, timer) {
        // A stopped shot's time goes into the field (whole seconds).
        final seconds = timer.elapsed?.inSeconds;
        if (seconds != null && seconds > 0) _time.text = '$seconds';
      });
      ref.listen(pourOverTimerProvider, (_, timer) {
        // A stopped pour-over's time is its total time.
        final seconds = timer.elapsed?.inSeconds;
        if (seconds != null && seconds > 0) _totalTime.text = '$seconds';
      });
      ref.listen(brewTimerProvider, (_, timer) {
        // A stopped French press or AeroPress's time is its steep or brew
        // time, which sits in the shared time field.
        final seconds = timer.clock.elapsed?.inSeconds;
        if (seconds != null && seconds > 0) _totalTime.text = '$seconds';
      });
      ref.listen(steepTimerProvider, (_, timer) {
        // A stopped steep's time is the steep time.
        final seconds = timer.clock.elapsed?.inSeconds;
        if (seconds != null && seconds > 0) _steep.text = '$seconds';
      });
    }
    // The hints are written for espresso.
    final hint = widget.showHint && espresso && beanId != null
        ? ref.watch(dialInHintProvider(beanId))
        : null;
    final changes = _changes(beans, beanId, teas, teaId);
    return Form(
      key: _formKey,
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          MethodSelector(
            key: const Key('method-selector'),
            value: method,
            onChanged: (m) => setState(() => _chosenMethod = m),
          ),
          const SizedBox(height: 16),
          if (widget.showTimer) ...[
            switch (method) {
              BrewMethod.espresso => const ShotTimerCard(),
              BrewMethod.pourOver => PourOverTimerCard(
                // Follows the Bloom time field as it is typed.
                bloomSeconds: bloomTarget(parseWholeNumber(_bloomTime.text)),
              ),
              BrewMethod.tea => _steepTimer(teas, teaId),
              BrewMethod.frenchPress ||
              BrewMethod.aeroPress => _brewTimer(method),
              // Hours-long: a countdown would not help.
              BrewMethod.gongfu ||
              BrewMethod.drip ||
              BrewMethod.coldBrew => const SizedBox.shrink(),
            },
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
          if (isTea)
            _teaField(theme, teas, teaId, changes['tea'])
          else
            _beanField(theme, beans, beanId, changes['bean']),
          const SizedBox(height: 16),
          ...switch (method) {
            BrewMethod.espresso => _espressoFields(theme, changes),
            BrewMethod.pourOver => _pourOverFields(theme, changes),
            BrewMethod.tea => _teaFields(theme, changes),
            BrewMethod.drip => _dripFields(theme, changes),
            BrewMethod.frenchPress => _frenchPressFields(theme, changes),
            BrewMethod.aeroPress => _aeroPressFields(theme, changes),
            BrewMethod.coldBrew => _coldBrewFields(theme, changes),
            BrewMethod.gongfu => const [],
          },
          const SizedBox(height: 24),
          Text('How did it taste?', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          TasteSelector(
            kind: method.kind,
            value: _taste,
            onChanged: (t) => setState(() => _taste = t),
          ),
          FlavorSelector(
            kind: method.kind,
            value: _flavors.intersection(offeredFlavors),
            onChanged: (tags) => setState(
              () =>
                  _flavors = {...tags, ..._flavors.difference(offeredFlavors)},
            ),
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

  Widget _doseField(Map<String, String> changes) => _numberField(
    key: const Key('dose-field'),
    controller: _dose,
    label: 'Dose',
    suffix: 'g',
    hint: '18',
    validator: validateDose,
    was: changes['dose'],
  );

  Widget _tempField(
    Map<String, String> changes, {
    required String hint,
    FormFieldValidator<String> validator = validateTemperature,
  }) => _numberField(
    key: const Key('temp-field'),
    controller: _temp,
    label: 'Temp',
    suffix: '°C',
    hint: hint,
    validator: validator,
    was: changes['temp'],
  );

  Widget _grindField(Map<String, String> changes) => TextFormField(
    key: const Key('grind-field'),
    controller: _grind,
    decoration: _marked(
      const InputDecoration(labelText: 'Grind', border: OutlineInputBorder()),
      changes['grind'],
    ),
    inputFormatters: [LengthLimitingTextInputFormatter(20)],
    textInputAction: TextInputAction.next,
  );

  Widget _secondsField({
    required Key key,
    required TextEditingController controller,
    required String label,
    required String hint,
    required FormFieldValidator<String> validator,
    String? was,
  }) => TextFormField(
    key: key,
    controller: controller,
    decoration: _marked(
      InputDecoration(
        labelText: label,
        suffixText: 's',
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      was,
    ),
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    validator: validator,
    textInputAction: TextInputAction.next,
  );

  /// Dose, yield and ratio; temperature, grind and shot time.
  List<Widget> _espressoFields(ThemeData theme, Map<String, String> changes) =>
      [
        _row([
          _doseField(changes),
          _numberField(
            key: const Key('yield-field'),
            controller: _yield,
            label: 'Yield',
            suffix: 'g',
            hint: '36',
            validator: validateYield,
            was: changes['yield'],
          ),
          _ratioBox(theme, BrewMethod.espresso),
        ]),
        const SizedBox(height: 16),
        _row([
          _tempField(changes, hint: '93'),
          _grindField(changes),
          _secondsField(
            key: const Key('time-field'),
            controller: _time,
            label: 'Time',
            hint: '28',
            validator: validateShotTime,
            was: changes['time'],
          ),
        ]),
      ];

  /// Dose, water and ratio; temperature, grind and total time; then the
  /// bloom and the pours.
  List<Widget> _pourOverFields(ThemeData theme, Map<String, String> changes) =>
      [
        _row([
          _doseField(changes),
          _numberField(
            key: const Key('water-field'),
            controller: _water,
            label: 'Water',
            suffix: 'g',
            hint: '250',
            validator: validateWater,
            was: changes['water'],
          ),
          _ratioBox(theme, BrewMethod.pourOver),
        ]),
        const SizedBox(height: 16),
        _row([
          _tempField(changes, hint: '94'),
          _grindField(changes),
          _secondsField(
            key: const Key('total-time-field'),
            controller: _totalTime,
            label: 'Time',
            hint: '180',
            validator: validateTotalTime,
            was: changes['totalTime'],
          ),
        ]),
        const SizedBox(height: 16),
        _row([
          _numberField(
            key: const Key('bloom-water-field'),
            controller: _bloomWater,
            label: 'Bloom',
            suffix: 'g',
            hint: '45',
            validator: validateBloomWater,
            was: changes['bloomWater'],
          ),
          _secondsField(
            key: const Key('bloom-time-field'),
            controller: _bloomTime,
            label: 'Bloom time',
            hint: '40',
            validator: validateBloomTime,
            was: changes['bloomTime'],
          ),
          TextFormField(
            key: const Key('pours-field'),
            controller: _pours,
            decoration: _marked(
              const InputDecoration(
                labelText: 'Pours',
                hintText: '3',
                border: OutlineInputBorder(),
              ),
              changes['pours'],
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: validatePours,
            textInputAction: TextInputAction.next,
          ),
        ]),
      ];

  /// Dose, water and ratio; temperature, grind and brew time; then the
  /// machine. A drip machine does the pouring, so there is no bloom or pours.
  List<Widget> _dripFields(ThemeData theme, Map<String, String> changes) => [
    _row([
      _doseField(changes),
      _numberField(
        key: const Key('water-field'),
        controller: _water,
        label: 'Water',
        suffix: 'g',
        hint: '500',
        validator: validateWater,
        was: changes['water'],
      ),
      _ratioBox(theme, BrewMethod.drip),
    ]),
    const SizedBox(height: 16),
    _row([
      _tempField(changes, hint: '93'),
      _grindField(changes),
      _secondsField(
        key: const Key('total-time-field'),
        controller: _totalTime,
        label: 'Brew time',
        hint: '330',
        validator: validateTotalTime,
        was: changes['totalTime'],
      ),
    ]),
    const SizedBox(height: 16),
    TextFormField(
      key: const Key('machine-field'),
      controller: _machine,
      decoration: _marked(
        const InputDecoration(
          labelText: 'Machine',
          hintText: 'Moccamaster',
          border: OutlineInputBorder(),
        ),
        changes['machine'],
      ),
      onChanged: (_) => _machineTouched = true,
      inputFormatters: [LengthLimitingTextInputFormatter(40)],
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
    ),
  ];

  /// Dose, water and ratio; then temperature, grind and steep time.
  List<Widget> _frenchPressFields(
    ThemeData theme,
    Map<String, String> changes,
  ) => [
    _row([
      _doseField(changes),
      _numberField(
        key: const Key('water-field'),
        controller: _water,
        label: 'Water',
        suffix: 'g',
        hint: '500',
        validator: validateWater,
        was: changes['water'],
      ),
      _ratioBox(theme, BrewMethod.frenchPress),
    ]),
    const SizedBox(height: 16),
    _row([
      _tempField(changes, hint: '95'),
      _grindField(changes),
      _secondsField(
        key: const Key('total-time-field'),
        controller: _totalTime,
        label: 'Steep time',
        hint: '240',
        validator: validateTotalTime,
        was: changes['totalTime'],
      ),
    ]),
  ];

  /// Dose, water and ratio; temperature, grind and brew time; then whether it
  /// was inverted.
  List<Widget> _aeroPressFields(ThemeData theme, Map<String, String> changes) =>
      [
        _row([
          _doseField(changes),
          _numberField(
            key: const Key('water-field'),
            controller: _water,
            label: 'Water',
            suffix: 'g',
            hint: '230',
            validator: validateWater,
            was: changes['water'],
          ),
          _ratioBox(theme, BrewMethod.aeroPress),
        ]),
        const SizedBox(height: 16),
        _row([
          _tempField(changes, hint: '85'),
          _grindField(changes),
          _secondsField(
            key: const Key('total-time-field'),
            controller: _totalTime,
            label: 'Brew time',
            hint: '120',
            validator: validateTotalTime,
            was: changes['totalTime'],
          ),
        ]),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              key: const Key('inverted-chip'),
              label: const Text('Inverted'),
              selected: _inverted,
              onSelected: (on) => setState(() => _inverted = on),
            ),
          ],
        ),
        if (changes['inverted'] != null) ...[
          const SizedBox(height: 4),
          Text(
            'Was ${changes['inverted']}',
            key: const Key('inverted-was'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.secondary,
            ),
          ),
        ],
      ];

  /// The steep timer, counting down from the Steep field as it is typed, or
  /// the usual time for the chosen tea's type when that is empty.
  Widget _steepTimer(List<Tea> teas, String? teaId) {
    final entered = parseWholeNumber(_steep.text);
    final type = teas.where((t) => t.id == teaId).firstOrNull?.type;
    final target = steepTarget(entered, type);
    final typed = entered != null && entered == target;
    return SteepTimerCard(
      targetSeconds: target,
      basis: typed
          ? null
          : type == null
          ? 'usual for tea'
          : 'usual for ${type.label.toLowerCase()} tea',
    );
  }

  /// Dose, water and ratio; grind and steep time in hours; then whether it is
  /// a concentrate, and how much it was diluted with. A cold brew steeps at
  /// fridge or room temperature, so there is no temperature field.
  List<Widget> _coldBrewFields(ThemeData theme, Map<String, String> changes) =>
      [
        _row([
          _doseField(changes),
          _numberField(
            key: const Key('water-field'),
            controller: _water,
            label: 'Water',
            suffix: 'g',
            hint: '800',
            validator: validateWater,
            was: changes['water'],
          ),
          _ratioBox(theme, BrewMethod.coldBrew),
        ]),
        const SizedBox(height: 16),
        _row([
          _grindField(changes),
          _numberField(
            key: const Key('steep-hours-field'),
            controller: _steepHours,
            label: 'Steep time',
            suffix: 'h',
            hint: '16',
            validator: validateSteepHours,
            was: changes['steepHours'],
          ),
        ]),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              key: const Key('concentrate-chip'),
              label: const Text('Concentrate'),
              selected: _concentrate,
              onSelected: (on) => setState(() => _concentrate = on),
            ),
          ],
        ),
        if (changes['concentrate'] != null) ...[
          const SizedBox(height: 4),
          Text(
            'Was ${changes['concentrate']}',
            key: const Key('concentrate-was'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.secondary,
            ),
          ),
        ],
        if (_concentrate) ...[
          const SizedBox(height: 16),
          _numberField(
            key: const Key('dilution-field'),
            controller: _dilution,
            label: 'Diluted with',
            suffix: 'g',
            hint: '400',
            validator: validateDilution,
            was: changes['dilution'],
          ),
        ],
      ];

  /// The brew timer for a French press or an AeroPress, counting down from
  /// the time field as it is typed, or the usual time for the method when that
  /// is empty.
  Widget _brewTimer(BrewMethod method) {
    final entered = parseWholeNumber(_totalTime.text);
    final target = brewTarget(entered, method)!;
    return SteepTimerCard(
      provider: brewTimerProvider,
      words: TimerWords.brew,
      targetSeconds: target,
      basis: entered != null && entered == target
          ? null
          : 'usual for ${method.label}',
    );
  }

  /// Leaf, water and ratio; temperature, steep time and vessel; then what
  /// was added to the cup. The leaf amount is the brew's dose.
  List<Widget> _teaFields(ThemeData theme, Map<String, String> changes) => [
    _row([
      _numberField(
        key: const Key('dose-field'),
        controller: _dose,
        label: 'Leaf',
        suffix: 'g',
        hint: '2.5',
        validator: validateLeaf,
        was: changes['dose'],
      ),
      _numberField(
        key: const Key('tea-water-field'),
        controller: _teaWater,
        label: 'Water',
        suffix: 'ml',
        hint: '250',
        validator: validateTeaWater,
        was: changes['teaWater'],
      ),
      _ratioBox(theme, BrewMethod.tea),
    ]),
    const SizedBox(height: 16),
    _row([
      _tempField(changes, hint: '85', validator: validateTeaTemperature),
      _secondsField(
        key: const Key('steep-field'),
        controller: _steep,
        label: 'Steep',
        hint: '180',
        validator: validateSteepTime,
        was: changes['steep'],
      ),
      _vesselField(changes['vessel']),
    ]),
    const SizedBox(height: 16),
    Text('Added', style: theme.textTheme.titleSmall),
    const SizedBox(height: 8),
    Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final addition in TeaAddition.values)
          FilterChip(
            key: Key('addition-${addition.name}'),
            label: Text(addition.label),
            selected: _additions.contains(addition),
            onSelected: (on) => setState(() {
              _additions = {..._additions};
              on ? _additions.add(addition) : _additions.remove(addition);
            }),
          ),
      ],
    ),
    if (changes['additions'] != null) ...[
      const SizedBox(height: 4),
      Text(
        'Was ${changes['additions']}',
        key: const Key('additions-was'),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.secondary,
        ),
      ),
    ],
  ];

  Widget _vesselField(String? was) => InputDecorator(
    decoration: _marked(
      const InputDecoration(labelText: 'Vessel', border: OutlineInputBorder()),
      was,
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<Vessel?>(
        key: const Key('vessel-field'),
        isExpanded: true,
        isDense: true,
        value: _vessel,
        items: [
          const DropdownMenuItem<Vessel?>(child: Text('None')),
          for (final vessel in Vessel.values)
            DropdownMenuItem<Vessel?>(
              value: vessel,
              child: Text(vessel.label, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (v) => setState(() => _vessel = v),
      ),
    ),
  );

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
          'No beans yet. Add one in the Pantry tab.',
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

  Widget _teaField(
    ThemeData theme,
    List<Tea> teas,
    String? teaId,
    String? was,
  ) {
    if (teas.isEmpty) {
      return InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Tea',
          border: OutlineInputBorder(),
        ),
        child: Text(
          'No teas yet. Add one in the Pantry tab.',
          key: const Key('no-teas-note'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    // A tea that no longer exists reads as "None"; the link itself is kept
    // (see _currentTeaId).
    final shown = teas.any((t) => t.id == teaId) ? teaId : null;
    return InputDecorator(
      decoration: _marked(
        const InputDecoration(labelText: 'Tea', border: OutlineInputBorder()),
        was,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          key: const Key('tea-field'),
          isExpanded: true,
          isDense: true,
          value: shown,
          items: [
            const DropdownMenuItem<String?>(child: Text('None')),
            for (final tea in teas)
              DropdownMenuItem<String?>(
                value: tea.id,
                child: Text(tea.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => setState(() {
            _teaTouched = true;
            _chosenTeaId = id;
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

  Widget _ratioBox(ThemeData theme, BrewMethod method) {
    final ratio = _ratioText(method);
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
