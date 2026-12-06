import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../../../core/database/database_providers.dart';
import '../domain/brew_cleanup.dart';
import '../domain/brew_repository.dart';
import '../domain/brew.dart';
import '../domain/brew_method.dart';
import '../domain/last_drip_machine.dart';
import '../domain/last_used_method.dart';
import 'drift_brew_repository.dart';

/// The brew store. Tests override this with a fake.
final brewRepositoryProvider = Provider<BrewRepository>(
  (ref) => DriftBrewRepository(ref.watch(appDatabaseProvider)),
);

/// Live list of brews, newest first.
final brewsProvider = StreamProvider<List<Brew>>(
  (ref) => ref.watch(brewRepositoryProvider).watchAll(),
);

/// The method of the newest brew (espresso when there are none or they are
/// still loading). The Log form starts on it.
final lastUsedMethodProvider = Provider<BrewMethod>(
  (ref) => lastUsedMethod(ref.watch(brewsProvider).value ?? const []),
);

/// The machine of the newest drip brew that names one (null when there is
/// none or the brews are still loading). The Log form fills it in.
final lastDripMachineProvider = Provider<String?>(
  (ref) => lastDripMachine(ref.watch(brewsProvider).value ?? const []),
);

/// Live view of one brew by id; null when it doesn't exist or is deleted.
final brewProvider = StreamProvider.autoDispose.family<Brew?, String>(
  (ref, id) => ref.watch(brewRepositoryProvider).watchById(id),
);

/// Removes long-deleted brews. Runs once when first read, at app start.
///
/// A failure here must never affect the app, so errors are swallowed and
/// count as "removed nothing". Returns how many brews were removed.
final brewCleanupProvider = FutureProvider<int>((ref) async {
  try {
    return await purgeExpiredDeletions(
      ref.watch(brewRepositoryProvider),
      ref.read(nowProvider)(),
    );
  } catch (_) {
    return 0;
  }
});
