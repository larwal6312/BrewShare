import 'package:drift/drift.dart';

import '../domain/tea.dart';

/// Teas in the library. Rows are never removed on delete: [deletedAt] is set,
/// as for beans.
@DataClassName('TeaRow')
class Teas extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => textEnum<TeaType>().nullable()();
  TextColumn get vendor => text().nullable()();
  TextColumn get origin => text().nullable()();
  IntColumn get harvestYear => integer().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
