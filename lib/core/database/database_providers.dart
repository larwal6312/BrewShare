import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The on-device database, opened on first use and closed with the app.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onDevice();
  ref.onDispose(db.close);
  return db;
});
