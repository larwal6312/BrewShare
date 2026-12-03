import '../../../core/cleanup/retention.dart';
import 'tea_repository.dart';

/// Permanently removes teas deleted longer ago than [retention] (as of
/// [now]). Returns how many were removed.
Future<int> purgeExpiredDeletedTeas(
  TeaRepository repository,
  DateTime now, {
  Duration retention = deletedDataRetention,
}) => repository.purgeDeletedBefore(now.subtract(retention));
