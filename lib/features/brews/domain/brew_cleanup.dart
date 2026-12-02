import '../../../core/cleanup/retention.dart';
import 'brew_repository.dart';

/// How long a deleted brew is kept before it is removed for good.
const deletedBrewRetention = deletedDataRetention;

/// Permanently removes brews deleted longer ago than [retention] (as of
/// [now]). Returns how many were removed.
Future<int> purgeExpiredDeletions(
  BrewRepository repository,
  DateTime now, {
  Duration retention = deletedBrewRetention,
}) => repository.purgeDeletedBefore(now.subtract(retention));
