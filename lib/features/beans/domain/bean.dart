/// How dark the beans are roasted.
enum RoastLevel {
  light('Light'),
  medium('Medium'),
  dark('Dark');

  const RoastLevel(this.label);

  /// Text shown in the UI.
  final String label;
}

/// A coffee: what it is called and where it comes from. Entered once.
///
/// Each time you buy it, that is a [Bag] with its own roast date and size.
/// Immutable.
class Bean {
  const Bean({
    required this.id,
    required this.name,
    this.roaster,
    this.origin,
    this.roastLevel,
  });

  /// Stable unique id (a UUID string).
  final String id;

  /// What you call it, like "Guji Natural".
  final String name;

  final String? roaster;
  final String? origin;
  final RoastLevel? roastLevel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Bean &&
          other.id == id &&
          other.name == name &&
          other.roaster == roaster &&
          other.origin == origin &&
          other.roastLevel == roastLevel;

  @override
  int get hashCode => Object.hash(id, name, roaster, origin, roastLevel);

  @override
  String toString() => 'Bean($id, $name)';
}
