import '../../brews/domain/brew.dart';
import 'tea.dart';

/// The tea used in the most recent brew that has a tea which still exists,
/// or null if there is none. Used to pre-select the tea when logging.
String? lastUsedTeaId(Iterable<Brew> brews, Iterable<Tea> teas) {
  final existing = {for (final t in teas) t.id};
  Brew? latest;
  for (final brew in brews) {
    final id = brew.teaId;
    if (id == null || !existing.contains(id)) continue;
    if (latest == null || brew.brewedAt.isAfter(latest.brewedAt)) latest = brew;
  }
  return latest?.teaId;
}
