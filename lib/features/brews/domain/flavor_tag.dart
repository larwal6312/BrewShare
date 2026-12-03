import 'brew_method.dart';

/// A heading that flavor tags are shown under. Only used for display, never
/// stored.
enum FlavorGroup {
  fruity('Fruity'),
  sweet('Sweet'),
  nutty('Nutty'),
  floral('Floral'),
  roasty('Roasty'),
  other('Other'),
  vegetal('Vegetal'),
  earthy('Earthy');

  const FlavorGroup(this.label);
  final String label;
}

/// What you tasted in a brew. A fixed list (a simplified flavor wheel), so
/// the data stays clean: no typos or near-duplicates.
///
/// Coffee and tea each offer their own selection, in their own groups (see
/// [flavorGroupsFor]). A flavor both can have, like honey, is one tag.
///
/// Stored by [name], so renaming a value here would orphan saved data. Add
/// new tags at the end.
enum FlavorTag {
  citrus('Citrus'),
  berry('Berry'),
  stoneFruit('Stone fruit'),
  tropical('Tropical'),
  chocolate('Chocolate'),
  caramel('Caramel'),
  honey('Honey'),
  vanilla('Vanilla'),
  nutty('Nutty'),
  almond('Almond'),
  hazelnut('Hazelnut'),
  floral('Floral'),
  jasmine('Jasmine'),
  smoky('Smoky'),
  toasty('Toasty'),
  tobacco('Tobacco'),
  spicy('Spicy'),
  earthy('Earthy'),
  winey('Winey'),
  grassy('Grassy'),
  seaweed('Seaweed'),
  vegetal('Vegetal'),
  orchid('Orchid'),
  malty('Malty'),
  woody('Woody'),
  mineral('Mineral'),
  umami('Umami');

  const FlavorTag(this.label);

  /// Text shown in the UI.
  final String label;
}

const _coffeeFlavors = <FlavorGroup, List<FlavorTag>>{
  FlavorGroup.fruity: [
    FlavorTag.citrus,
    FlavorTag.berry,
    FlavorTag.stoneFruit,
    FlavorTag.tropical,
  ],
  FlavorGroup.sweet: [
    FlavorTag.chocolate,
    FlavorTag.caramel,
    FlavorTag.honey,
    FlavorTag.vanilla,
  ],
  FlavorGroup.nutty: [FlavorTag.nutty, FlavorTag.almond, FlavorTag.hazelnut],
  FlavorGroup.floral: [FlavorTag.floral, FlavorTag.jasmine],
  FlavorGroup.roasty: [FlavorTag.smoky, FlavorTag.toasty, FlavorTag.tobacco],
  FlavorGroup.other: [FlavorTag.spicy, FlavorTag.earthy, FlavorTag.winey],
};

const _teaFlavors = <FlavorGroup, List<FlavorTag>>{
  FlavorGroup.vegetal: [FlavorTag.grassy, FlavorTag.seaweed, FlavorTag.vegetal],
  FlavorGroup.floral: [FlavorTag.floral, FlavorTag.jasmine, FlavorTag.orchid],
  FlavorGroup.fruity: [FlavorTag.citrus, FlavorTag.stoneFruit, FlavorTag.berry],
  FlavorGroup.sweet: [FlavorTag.honey, FlavorTag.caramel, FlavorTag.malty],
  FlavorGroup.roasty: [FlavorTag.toasty, FlavorTag.smoky, FlavorTag.nutty],
  FlavorGroup.earthy: [
    FlavorTag.woody,
    FlavorTag.mineral,
    FlavorTag.earthy,
    FlavorTag.umami,
  ],
};

/// The flavor tags offered for [kind], by group, in display order.
Map<FlavorGroup, List<FlavorTag>> flavorGroupsFor(DrinkKind kind) =>
    switch (kind) {
      DrinkKind.coffee => _coffeeFlavors,
      DrinkKind.tea => _teaFlavors,
    };

/// Every tag offered for [kind], in display order.
List<FlavorTag> flavorTagsFor(DrinkKind kind) => [
  for (final tags in flavorGroupsFor(kind).values) ...tags,
];
