import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/database/database_providers.dart';
import '../../brews/data/brew_providers.dart';
import '../domain/bag.dart';
import '../domain/bag_selection.dart';
import '../domain/bean.dart';
import '../domain/bean_cleanup.dart';
import '../domain/bean_repository.dart';
import '../domain/bean_usage.dart';
import 'drift_bean_repository.dart';

/// The bean store. Tests override this with a fake.
final beanRepositoryProvider = Provider<BeanRepository>(
  (ref) => DriftBeanRepository(ref.watch(appDatabaseProvider)),
);

/// Live list of beans, most recently added first.
final beansProvider = StreamProvider<List<Bean>>(
  (ref) => ref.watch(beanRepositoryProvider).watchAll(),
);

/// Live list of every bag of every bean.
final bagsProvider = StreamProvider<List<Bag>>(
  (ref) => ref.watch(beanRepositoryProvider).watchBags(),
);

/// Removes long-deleted beans and bags. Runs once when first read, at app
/// start.
///
/// A failure here must never affect the app, so errors are swallowed and
/// count as "removed nothing". Returns how many rows were removed.
final beanCleanupProvider = FutureProvider<int>((ref) async {
  try {
    return await purgeExpiredDeletedBeans(
      ref.watch(beanRepositoryProvider),
      ref.read(nowProvider)(),
    );
  } catch (_) {
    return 0;
  }
});

/// Grams used up per bag id, worked out from the shots that exist right now.
///
/// Nothing is stored: editing, deleting or restoring a shot changes this at
/// once. Empty until shots have loaded.
final bagUsageProvider = Provider<Map<String, double>>(
  (ref) => gramsUsedByBag(ref.watch(brewsProvider).value ?? const []),
);

/// The bag being used for each bean, by bean id: the oldest bag with beans
/// left (see [currentBag]). A bean with no bag in use has no entry.
final currentBagsProvider = Provider<Map<String, Bag>>((ref) {
  final bags = ref.watch(bagsProvider).value ?? const <Bag>[];
  final used = ref.watch(bagUsageProvider);
  final byBean = <String, List<Bag>>{};
  for (final bag in bags) {
    byBean.putIfAbsent(bag.beanId, () => []).add(bag);
  }
  return {
    for (final entry in byBean.entries)
      entry.key: ?currentBag(entry.value, used),
  };
});

/// Ids of beans that have bags, all of them used up.
final allUsedUpBeanIdsProvider = Provider<Set<String>>((ref) {
  final bags = ref.watch(bagsProvider).value ?? const <Bag>[];
  final current = ref.watch(currentBagsProvider);
  return {
    for (final bag in bags)
      if (!current.containsKey(bag.beanId)) bag.beanId,
  };
});

/// The day each used-up bag is taken out of the list, by bag id. A bag with
/// beans left (or of unknown size) has no entry.
final bagRemovalDatesProvider = Provider<Map<String, DateTime>>((ref) {
  final bags = ref.watch(bagsProvider).value ?? const <Bag>[];
  final brews = ref.watch(brewsProvider).value ?? const [];
  final used = ref.watch(bagUsageProvider);
  return {
    for (final bag in bags) bag.id: ?removalDate(bag, used[bag.id] ?? 0, brews),
  };
});

/// Removes bags that have been used up for [usedUpBagRetention]. Runs once
/// when first read, at app start.
///
/// The bags are deleted the normal way, so they are cleaned out for good after
/// the usual retention time. A failure here must never affect the app, so
/// errors are swallowed and count as "removed nothing". Returns how many bags
/// were removed.
final bagCleanupProvider = FutureProvider<int>((ref) async {
  try {
    final beans = ref.watch(beanRepositoryProvider);
    final bags = await beans.getBags();
    final brews = await ref.watch(brewRepositoryProvider).getAll();
    final expired = expiredBagIds(bags, brews, ref.read(nowProvider)());
    for (final id in expired) {
      await beans.deleteBag(id);
    }
    return expired.length;
  } catch (_) {
    return 0;
  }
});

/// Bean names by id, for showing which bean a shot used. Empty until beans
/// have loaded; a deleted bean is simply missing.
final beanNamesProvider = Provider<Map<String, String>>(
  (ref) => {
    for (final bean in ref.watch(beansProvider).value ?? const [])
      bean.id: bean.name,
  },
);

/// The bean used in the most recent shot, if it still exists. Pre-selected in
/// the log form.
final lastUsedBeanIdProvider = Provider<String?>(
  (ref) => lastUsedBeanId(
    ref.watch(brewsProvider).value ?? const [],
    ref.watch(beansProvider).value ?? const [],
  ),
);
