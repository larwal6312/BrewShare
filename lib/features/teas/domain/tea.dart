/// What kind of tea it is.
///
/// The enum [name]s are stored in the database, so they must never be
/// renamed. Add new types at the end.
enum TeaType {
  green('Green'),
  white('White'),
  oolong('Oolong'),
  black('Black'),
  puerh('Puerh'),
  herbal('Herbal');

  const TeaType(this.label);

  /// Text shown in the UI.
  final String label;
}

/// A tea: what it is called, what kind it is and where it comes from. Entered
/// once, then picked each time it is brewed.
///
/// Immutable.
class Tea {
  const Tea({
    required this.id,
    required this.name,
    this.type,
    this.vendor,
    this.origin,
    this.harvestYear,
  });

  /// Stable unique id (a UUID string).
  final String id;

  /// What you call it, like "Da Hong Pao".
  final String name;

  final TeaType? type;

  /// Who sold it.
  final String? vendor;

  /// Where it was grown, like "Wuyi, China".
  final String? origin;

  /// The year it was picked.
  final int? harvestYear;

  /// A copy with the given fields replaced. Fields left out keep their value.
  ///
  /// This cannot clear an optional field back to null.
  Tea copyWith({
    String? id,
    String? name,
    TeaType? type,
    String? vendor,
    String? origin,
    int? harvestYear,
  }) => Tea(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    vendor: vendor ?? this.vendor,
    origin: origin ?? this.origin,
    harvestYear: harvestYear ?? this.harvestYear,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Tea &&
          other.id == id &&
          other.name == name &&
          other.type == type &&
          other.vendor == vendor &&
          other.origin == origin &&
          other.harvestYear == harvestYear;

  @override
  int get hashCode => Object.hash(id, name, type, vendor, origin, harvestYear);

  @override
  String toString() => 'Tea($id, $name)';
}
