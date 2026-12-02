/// A group of related flavor tags, in the order they are shown.
enum FlavorGroup {
  fruity('Fruity'),
  sweet('Sweet'),
  nutty('Nutty'),
  floral('Floral'),
  roasty('Roasty'),
  other('Other');

  const FlavorGroup(this.label);
  final String label;
}

/// What you tasted in a shot. A fixed list (a simplified flavor wheel), so
/// the data stays clean: no typos or near-duplicates.
///
/// Stored by [name], so renaming a value here would orphan saved data.
enum FlavorTag {
  citrus('Citrus', FlavorGroup.fruity),
  berry('Berry', FlavorGroup.fruity),
  stoneFruit('Stone fruit', FlavorGroup.fruity),
  tropical('Tropical', FlavorGroup.fruity),
  chocolate('Chocolate', FlavorGroup.sweet),
  caramel('Caramel', FlavorGroup.sweet),
  honey('Honey', FlavorGroup.sweet),
  vanilla('Vanilla', FlavorGroup.sweet),
  nutty('Nutty', FlavorGroup.nutty),
  almond('Almond', FlavorGroup.nutty),
  hazelnut('Hazelnut', FlavorGroup.nutty),
  floral('Floral', FlavorGroup.floral),
  jasmine('Jasmine', FlavorGroup.floral),
  smoky('Smoky', FlavorGroup.roasty),
  toasty('Toasty', FlavorGroup.roasty),
  tobacco('Tobacco', FlavorGroup.roasty),
  spicy('Spicy', FlavorGroup.other),
  earthy('Earthy', FlavorGroup.other),
  winey('Winey', FlavorGroup.other);

  const FlavorTag(this.label, this.group);

  /// Text shown in the UI.
  final String label;
  final FlavorGroup group;

  /// The tags of [group], in list order.
  static List<FlavorTag> inGroup(FlavorGroup group) => [
    for (final tag in values)
      if (tag.group == group) tag,
  ];
}
