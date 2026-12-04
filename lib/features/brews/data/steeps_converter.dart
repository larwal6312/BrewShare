import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/brew_details.dart';

/// Stores a gongfu session's steeps as JSON text, like
/// `[{"s":20},{"s":25,"note":"sweeter"}]`. A steep without a whole number of
/// seconds above zero is dropped on reading, and a note that isn't text is
/// ignored.
class SteepsConverter extends TypeConverter<List<Steep>, String> {
  const SteepsConverter();

  @override
  List<Steep> fromSql(String fromDb) {
    try {
      final decoded = jsonDecode(fromDb);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map && item['s'] is int && (item['s'] as int) > 0)
            Steep(
              seconds: item['s'] as int,
              note: item['note'] is String ? item['note'] as String : null,
            ),
      ];
    } catch (_) {
      // A damaged value must never stop the diary from loading.
      return const [];
    }
  }

  @override
  String toSql(List<Steep> value) => jsonEncode([
    for (final steep in value)
      {'s': steep.seconds, if (steep.note != null) 'note': steep.note},
  ]);
}
