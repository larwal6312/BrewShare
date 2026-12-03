import 'brew_details.dart';

/// The additions as one lower-case phrase: "with milk", "with milk and honey",
/// "with milk, honey and sugar". Empty when nothing was added.
String additionsPhrase(List<TeaAddition> additions) {
  final words = [for (final a in additions) a.label.toLowerCase()];
  return switch (words) {
    [] => '',
    [final only] => 'with $only',
    [...final rest, final last] => 'with ${rest.join(', ')} and $last',
  };
}

/// The additions as a list for a label, like "Milk, honey". Empty when
/// nothing was added.
String additionsList(List<TeaAddition> additions) {
  if (additions.isEmpty) return '';
  final text = additions.map((a) => a.label.toLowerCase()).join(', ');
  return text[0].toUpperCase() + text.substring(1);
}
