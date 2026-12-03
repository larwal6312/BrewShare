import 'tea.dart';

/// Where teas are stored. The UI depends on this, not on the database.
abstract interface class TeaRepository {
  /// Saves a new tea. Throws if a tea with the same id already exists.
  Future<void> add(Tea tea);

  /// Live list of teas by name (A to Z, ignoring case), without deleted ones.
  Stream<List<Tea>> watchAll();

  /// Replaces every field of the stored tea that has [Tea.id], including
  /// clearing optional fields that are now null. Keeps its creation time.
  /// Throws a [StateError] if there is no such tea or it is deleted.
  Future<void> update(Tea tea);

  /// Soft-deletes the tea with [id]. Does nothing if it doesn't exist or is
  /// already deleted. Its brews keep pointing at it.
  Future<void> delete(String id);

  /// Brings back a soft-deleted tea (the undo for [delete]). Does nothing if
  /// it isn't deleted.
  Future<void> restore(String id);

  /// Permanently removes teas deleted before [cutoff] and returns how many
  /// went. Live ones, and ones deleted at or after [cutoff], are left alone.
  Future<int> purgeDeletedBefore(DateTime cutoff);
}
