import 'package:drift/drift.dart';

import '../domain/bean.dart';

/// Coffees in the library. Rows are never removed on delete: [deletedAt] is
/// set, and a clean-up at app start removes them for good after the retention
/// time.
@DataClassName('BeanRow')
class Beans extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get roaster => text().nullable()();
  TextColumn get origin => text().nullable()();
  TextColumn get roastLevel => textEnum<RoastLevel>().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
