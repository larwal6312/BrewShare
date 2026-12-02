import 'package:drift/drift.dart';

/// One purchase of a bean. Soft-deleted and purged the same way as beans.
/// Deleting a bean deletes its bags at the same moment.
@DataClassName('BagRow')
class Bags extends Table {
  TextColumn get id => text()();

  /// The bean this is a bag of. Not a hard link: see [Beans].
  TextColumn get beanId => text()();
  DateTimeColumn get roastDate => dateTime().nullable()();
  RealColumn get sizeG => real().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
