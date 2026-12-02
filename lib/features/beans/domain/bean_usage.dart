import '../../brews/domain/brew.dart';
import 'bean.dart';

/// The bean used in the most recent shot that has a bean which still exists,
/// or null if there is none. Used to pre-select the bean when logging.
String? lastUsedBeanId(Iterable<Brew> brews, Iterable<Bean> beans) {
  final existing = {for (final b in beans) b.id};
  Brew? latest;
  for (final brew in brews) {
    final id = brew.beanId;
    if (id == null || !existing.contains(id)) continue;
    if (latest == null || brew.brewedAt.isAfter(latest.brewedAt)) latest = brew;
  }
  return latest?.beanId;
}
