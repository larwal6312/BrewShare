import 'espresso_brew.dart';

/// Where brews are stored. The UI depends on this, not on the database, so
/// tests can use a fake and a backend can be added later.
abstract interface class BrewRepository {
  /// Saves a new brew. Throws if a brew with the same id already exists.
  Future<void> add(EspressoBrew brew);

  /// Live list of brews, newest first, without deleted ones.
  Stream<List<EspressoBrew>> watchAll();

  /// Every live brew, newest first, read once (not a live stream).
  Future<List<EspressoBrew>> getAll();

  /// Live view of one brew. Emits null if it doesn't exist or is deleted.
  Stream<EspressoBrew?> watchById(String id);

  /// Replaces every field of the stored brew that has [EspressoBrew.id],
  /// including clearing optional fields that are now null. Keeps its creation
  /// time. Throws a [StateError] if there is no such brew or it is deleted.
  Future<void> update(EspressoBrew brew);

  /// Soft-deletes the brew with [id]. Does nothing if it doesn't exist or is
  /// already deleted.
  Future<void> delete(String id);

  /// Brings back a soft-deleted brew (the undo for [delete]). Does nothing if
  /// it doesn't exist or isn't deleted.
  Future<void> restore(String id);

  /// Permanently removes brews that were deleted before [cutoff] and returns
  /// how many. Brews that are still live, or were deleted at or after
  /// [cutoff], are left alone. Purged brews cannot be restored.
  Future<int> purgeDeletedBefore(DateTime cutoff);
}
