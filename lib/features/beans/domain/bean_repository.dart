import 'bag.dart';
import 'bean.dart';

/// Where beans and their bags are stored. The UI depends on this, not on the
/// database.
///
/// Beans and bags are kept together because deleting a bean has to delete its
/// bags in the same step, and undoing it has to bring both back.
abstract interface class BeanRepository {
  /// Saves a new bean together with its first bag. Throws if a bean with the
  /// same id already exists.
  Future<void> add(Bean bean, Bag firstBag);

  /// Live list of beans, most recently added first, without deleted ones.
  Stream<List<Bean>> watchAll();

  /// Replaces every field of the stored bean that has [Bean.id], including
  /// clearing optional fields that are now null. Keeps its creation time.
  /// Throws a [StateError] if there is no such bean or it is deleted.
  Future<void> update(Bean bean);

  /// Soft-deletes the bean with [id] and all its live bags, together. Does
  /// nothing if it doesn't exist or is already deleted.
  Future<void> delete(String id);

  /// Brings back a soft-deleted bean (the undo for [delete]), together with
  /// the bags that were deleted along with it. Bags deleted on their own
  /// earlier stay deleted. Does nothing if it isn't deleted.
  Future<void> restore(String id);

  /// Live list of every bag of every live bean, in no particular order.
  Stream<List<Bag>> watchBags();

  /// Every bag of every live bean, read once (not a live stream).
  Future<List<Bag>> getBags();

  /// Saves a new bag for an existing bean. Throws if the id already exists.
  Future<void> addBag(Bag bag);

  /// Replaces every field of the stored bag, including clearing the roast date
  /// or size. Keeps its creation time. Throws a [StateError] if there is no
  /// such bag or it is deleted.
  Future<void> updateBag(Bag bag);

  /// Soft-deletes the bag with [id]. Does nothing if it doesn't exist or is
  /// already deleted.
  Future<void> deleteBag(String id);

  /// Brings back a soft-deleted bag (the undo for [deleteBag]). Does nothing
  /// if it isn't deleted.
  Future<void> restoreBag(String id);

  /// Permanently removes beans and bags deleted before [cutoff] and returns
  /// how many rows went. Live ones, and ones deleted at or after [cutoff], are
  /// left alone.
  Future<int> purgeDeletedBefore(DateTime cutoff);
}
