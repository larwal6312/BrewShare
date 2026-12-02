import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/flavor_tag.dart';

/// Stores a shot's flavor tags as JSON text of their names, like
/// `["citrus","honey"]`.
class FlavorTagsConverter extends TypeConverter<List<FlavorTag>, String> {
  const FlavorTagsConverter();

  /// Names that are no longer tags (from a newer or older app version) are
  /// skipped, and repeats are dropped, so old data always loads.
  @override
  List<FlavorTag> fromSql(String fromDb) {
    try {
      final decoded = jsonDecode(fromDb);
      if (decoded is! List) return const [];
      final byName = {for (final t in FlavorTag.values) t.name: t};
      final seen = <FlavorTag>{};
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
  String toSql(List<FlavorTag> value) =>
      jsonEncode([for (final tag in value) tag.name]);
}
