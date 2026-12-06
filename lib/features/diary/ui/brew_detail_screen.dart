import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/date_format.dart';
import '../../../core/format/number_format.dart';
import '../../../core/widgets/undo_snackbar.dart';
import '../../beans/data/bean_providers.dart';
import '../../hints/domain/dial_in_hint.dart';
import '../../hints/ui/dial_in_hint_card.dart';
import '../../log/data/repeat_request.dart';
import '../../beans/domain/bag.dart';
import '../../beans/domain/bag_label.dart';
import '../../brews/domain/addition_text.dart';
import '../../brews/domain/flavor_tag.dart';
import '../../brews/data/brew_providers.dart';
import '../../brews/domain/brew.dart';
import '../../brews/domain/brew_method.dart';
import '../../brews/ui/brew_method_icon.dart';
import '../../brews/ui/rating_icon.dart';
import '../../teas/data/tea_providers.dart';
import 'edit_brew_screen.dart';

/// One brew in full: its method, every value that was logged, plus edit and
/// delete.
class BrewDetailScreen extends ConsumerWidget {
  const BrewDetailScreen({required this.brewId, super.key});

  final String brewId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brew = ref.watch(brewProvider(brewId));
    return brew.when(
      loading: () =>
          const _Frame(child: Center(child: CircularProgressIndicator())),
      error: (_, _) =>
          const _Frame(child: Center(child: Text('Could not load this brew.'))),
      data: (b) => b == null
          ? const _Frame(
              child: Center(child: Text('This brew no longer exists.')),
            )
          : _Detail(brew: b),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.child, this.method, this.actions});

  final Widget child;

  /// The brew's method, shown as the title; null until the brew is known.
  final BrewMethod? method;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final method = this.method;
    return Scaffold(
      appBar: AppBar(
        title: method == null
            ? const Text('Brew')
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  methodIcon(method, key: const Key('method-icon')),
                  const SizedBox(width: 8),
                  Text(method.label),
                ],
              ),
        actions: actions,
      ),
      body: child,
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.brew});

  final Brew brew;

  /// Deletes the shot, goes back, and offers Undo.
  void _delete(BuildContext context, WidgetRef ref) {
    final repo = ref.read(brewRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();

    repo
        .delete(brew.id)
        .then((_) {
          showUndoSnackBar(
            messenger,
            message: 'Brew deleted',
            onUndo: () => repo.restore(brew.id),
          );
        })
        .catchError((Object _) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Could not delete the brew.')),
          );
        });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final ratio = brew.ratioLabel;
    final espresso = brew.espresso;
    final pourOver = brew.pourOver;
    final tea = brew.tea;
    final drip = brew.drip;
    final frenchPress = brew.frenchPress;
    final aeroPress = brew.aeroPress;
    final coldBrew = brew.coldBrew;
    final teaName = ref.watch(teaNamesProvider)[brew.teaId];
    final beanName = ref.watch(beanNamesProvider)[brew.beanId];
    final bags = ref.watch(bagsProvider).value ?? const <Bag>[];
    final bagLines = _bagLines(brew, bags);
    // Only the newest tasted shot of a bean gets a hint: it is about what to
    // do next. The list of shots is read, not watched: it can't change while
    // this page is open, and watching it from a page that gets covered and
    // uncovered upsets Riverpod.
    final beanId = brew.beanId;
    final hint = beanId == null
        ? null
        : dialInHint([
            for (final s in ref.read(brewsProvider).value ?? const [])
              if (s.beanId == beanId) s,
          ]);
    // The hints are written for espresso.
    final showHint =
        espresso != null && hint != null && hint.forBrewId == brew.id;

    return _Frame(
      method: brew.method,
      actions: [
        IconButton(
          key: const Key('repeat-button'),
          icon: const Icon(Icons.repeat),
          tooltip: 'Repeat this brew',
          onPressed: () {
            ref.read(repeatRequestProvider.notifier).request(brew);
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        IconButton(
          key: const Key('edit-button'),
          icon: const Icon(Icons.edit_outlined),
          tooltip: 'Edit',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => EditBrewScreen(brew: brew)),
          ),
        ),
        IconButton(
          key: const Key('delete-button'),
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Delete',
          onPressed: () => _delete(context, ref),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(formatDateTime(brew.brewedAt), style: muted),
          const SizedBox(height: 16),
          if (beanName != null) _Row(label: 'Bean', value: beanName),
          if (bagLines.isNotEmpty)
            _Row(
              label: bagLines.length == 1 ? 'Bag' : 'Bags',
              value: bagLines.join('\n'),
            ),
          if (teaName != null) _Row(label: 'Tea', value: teaName),
          _Row(
            label: tea != null ? 'Leaf' : 'Dose',
            value: '${formatNumber(brew.doseG)} g',
          ),
          if (espresso != null)
            _Row(label: 'Yield', value: '${formatNumber(espresso.yieldG)} g'),
          if (pourOver != null)
            _Row(label: 'Water', value: '${formatNumber(pourOver.waterG)} g'),
          if (tea != null)
            _Row(label: 'Water', value: '${formatNumber(tea.waterG)} ml'),
          if (drip != null)
            _Row(label: 'Water', value: '${formatNumber(drip.waterG)} g'),
          if (frenchPress != null)
            _Row(
              label: 'Water',
              value: '${formatNumber(frenchPress.waterG)} g',
            ),
          if (aeroPress != null)
            _Row(label: 'Water', value: '${formatNumber(aeroPress.waterG)} g'),
          if (coldBrew != null)
            _Row(label: 'Water', value: '${formatNumber(coldBrew.waterG)} g'),
          if (ratio != '-') _Row(label: 'Ratio', value: ratio),
          if (tea?.steepS != null)
            _Row(label: 'Steep', value: formatMinutes(tea!.steepS!)),
          if (espresso?.shotTimeS != null)
            _Row(label: 'Time', value: '${espresso!.shotTimeS} s'),
          if (pourOver?.totalTimeS != null)
            _Row(label: 'Time', value: formatMinutes(pourOver!.totalTimeS!)),
          if (drip?.brewTimeS != null)
            _Row(label: 'Brew time', value: formatMinutes(drip!.brewTimeS!)),
          if (frenchPress?.steepS != null)
            _Row(label: 'Steep', value: formatMinutes(frenchPress!.steepS!)),
          if (coldBrew?.steepS != null)
            _Row(label: 'Steep', value: formatHours(coldBrew!.steepS!)),
          if (coldBrew != null)
            _Row(
              label: 'Type',
              value: coldBrew.concentrate ? 'Concentrate' : 'Ready to drink',
            ),
          if (coldBrew?.dilutionG != null)
            _Row(
              label: 'Dilution',
              value: '${formatNumber(coldBrew!.dilutionG!)} g',
            ),
          if (aeroPress?.brewTimeS != null)
            _Row(
              label: 'Brew time',
              value: formatMinutes(aeroPress!.brewTimeS!),
            ),
          if (aeroPress != null)
            _Row(
              label: 'Method',
              value: aeroPress.inverted ? 'Inverted' : 'Standard',
            ),
          if (pourOver?.bloomWaterG != null)
            _Row(
              label: 'Bloom',
              value: '${formatNumber(pourOver!.bloomWaterG!)} g',
            ),
          if (pourOver?.bloomS != null)
            _Row(label: 'Bloom time', value: '${pourOver!.bloomS} s'),
          if (pourOver?.pours != null)
            _Row(label: 'Pours', value: '${pourOver!.pours}'),
          if (brew.waterTempC != null)
            _Row(
              label: 'Temperature',
              value: '${formatNumber(brew.waterTempC!)} °C',
            ),
          if (drip?.machine != null)
            _Row(label: 'Machine', value: drip!.machine!),
          if (tea?.vessel != null)
            _Row(label: 'Vessel', value: tea!.vessel!.label),
          if (tea != null && tea.additions.isNotEmpty)
            _Row(label: 'Added', value: additionsList(tea.additions)),
          if (brew.grindSetting != null)
            _Row(label: 'Grind', value: brew.grindSetting!),
          if (espresso?.pressureBar != null)
            _Row(
              label: 'Pressure',
              value: '${formatNumber(espresso!.pressureBar!)} bar',
            ),
          if (espresso?.preinfusionS != null)
            _Row(label: 'Pre-infusion', value: '${espresso!.preinfusionS} s'),
          if (brew.taste != null)
            _Row(label: 'Taste', value: brew.taste!.label),
          if (brew.flavors.isNotEmpty) _Flavors(tags: brew.flavors),
          if (brew.rating != null)
            _Row(
              label: 'Rating',
              value: '${formatNumber(brew.rating!)} / 10',
              leading: RatingIcon(kind: brew.method.kind),
            ),
          if (brew.notes != null) ...[
            const SizedBox(height: 16),
            Text('Notes', style: muted),
            const SizedBox(height: 4),
            SelectableText(brew.notes!, style: theme.textTheme.bodyLarge),
          ],
          if (showHint) ...[
            const SizedBox(height: 24),
            DialInHintCard(hint: hint),
          ],
        ],
      ),
    );
  }
}

/// What to show for the bags a shot took its dose from: one line per bag.
///
/// A shot that took its whole dose from one bag just names the bag. Otherwise
/// each line also says how many grams came from that bag. A bag that has since
/// been removed is called that, since its details are gone.
List<String> _bagLines(Brew brew, List<Bag> bags) {
  final shares = brew.bagShares;
  if (shares.isEmpty) return const [];
  final byId = {for (final bag in bags) bag.id: bag};
  final plain = shares.length == 1 && shares.single.grams == brew.doseG;
  return [
    for (final share in shares)
      [
        byId[share.bagId] == null
            ? 'Removed bag'
            : bagLabel(byId[share.bagId]!),
        if (!plain) '${formatNumber(share.grams)} g',
      ].join(' · '),
  ];
}

/// The flavors tasted, as small chips under a label.
class _Flavors extends StatelessWidget {
  const _Flavors({required this.tags});

  final List<FlavorTag> tags;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Flavors',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            key: const Key('flavor-chips'),
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final tag in tags)
                Chip(
                  label: Text(tag.label),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.leading});

  final String label;
  final String value;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (leading != null) ...[leading!, const SizedBox(width: 6)],
          Text(
            value,
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}
