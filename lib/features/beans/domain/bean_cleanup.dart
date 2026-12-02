import '../../../core/cleanup/retention.dart';
import 'bean_repository.dart';

/// Permanently removes beans deleted longer ago than [retention] (as of
/// [now]). Returns how many were removed.
Future<int> purgeExpiredDeletedBeans(
  BeanRepository repository,
  DateTime now, {
  Duration retention = deletedDataRetention,
}) => repository.purgeDeletedBefore(now.subtract(retention));
