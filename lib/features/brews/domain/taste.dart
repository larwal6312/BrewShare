/// How a shot tasted overall. Drives the dial-in hint in a later step.
enum Taste {
  sour('Sour'),
  balanced('Balanced'),
  bitter('Bitter'),
  weak('Weak');

  const Taste(this.label);

  /// Text shown in the UI.
  final String label;
}
