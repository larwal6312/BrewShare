import 'dart:convert';

import 'package:drift/drift.dart';

/// Stores a list of enum values as JSON text of their names, like
/// `["citrus","honey"]`.
class EnumListConverter<T extends Enum> extends TypeConverter<List<T>, String> {
  const EnumListConverter(this.values);

  /// Every value of the enum, to look names up in.
  final List<T> values;

  /// Names that are no longer values (from a newer or older app version) are
  /// skipped, and repeats are dropped, so old data always loads.
  @override
  List<T> fromSql(String fromDb) {
    try {
      final decoded = jsonDecode(fromDb);
      if (decoded is! List) return const [];
      final byName = {for (final v in values) v.name: v};
      final seen = <T>{};
      return [
        for (final item in decoded)
          if (item is String && byName[item] != null && seen.add(byName[item]!))
            byName[item]!,
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  String toSql(List<T> value) => jsonEncode([for (final v in value) v.name]);
}
