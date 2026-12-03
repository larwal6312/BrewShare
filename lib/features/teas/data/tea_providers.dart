import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/database/database_providers.dart';
import '../../brews/data/brew_providers.dart';
import '../../brews/domain/brew.dart';
import '../domain/tea.dart';
import '../domain/tea_cleanup.dart';
import '../domain/tea_repository.dart';
import '../domain/tea_usage.dart';
import 'drift_tea_repository.dart';

/// The tea store. Tests override this with a fake.
final teaRepositoryProvider = Provider<TeaRepository>(
  (ref) => DriftTeaRepository(ref.watch(appDatabaseProvider)),
);

/// Live list of teas by name.
final teasProvider = StreamProvider<List<Tea>>(
  (ref) => ref.watch(teaRepositoryProvider).watchAll(),
);

/// Tea names by id, for showing which tea a brew used. Empty until teas have
/// loaded; a deleted tea is simply missing.
final teaNamesProvider = Provider<Map<String, String>>(
  (ref) => {
    for (final tea in ref.watch(teasProvider).value ?? const [])
      tea.id: tea.name,
  },
);

/// The tea of the latest brew that used one still in the library, or null.
/// The Log form starts on it.
final lastUsedTeaIdProvider = Provider<String?>(
  (ref) => lastUsedTeaId(
    ref.watch(brewsProvider).value ?? const [],
    ref.watch(teasProvider).value ?? const [],
  ),
);

/// The brews made with the tea that has this id, newest first. Empty until
/// brews have loaded.
final teaBrewsProvider = Provider.family<List<Brew>, String>(
  (ref, teaId) => [
    for (final brew in ref.watch(brewsProvider).value ?? const <Brew>[])
      if (brew.teaId == teaId) brew,
  ],
);

/// Removes long-deleted teas. Runs once when first read, at app start.
///
/// A failure here must never affect the app, so errors are swallowed and
/// count as "removed nothing". Returns how many teas were removed.
final teaCleanupProvider = FutureProvider<int>((ref) async {
  try {
    return await purgeExpiredDeletedTeas(
      ref.watch(teaRepositoryProvider),
      ref.read(nowProvider)(),
    );
  } catch (_) {
    return 0;
  }
});
