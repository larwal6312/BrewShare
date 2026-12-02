import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/bag_share.dart';

/// Stores a shot's bag shares as JSON text, like
/// `[{"bagId":"abc","grams":10.0},{"bagId":"def","grams":8.0}]`.
class BagSharesConverter extends TypeConverter<List<BagShare>, String> {
  const BagSharesConverter();

  @override
  List<BagShare> fromSql(String fromDb) {
    try {
      final decoded = jsonDecode(fromDb);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map && item['bagId'] is String && item['grams'] is num)
            BagShare(
              bagId: item['bagId'] as String,
              grams: (item['grams'] as num).toDouble(),
            ),
      ];
    } catch (_) {
      // A damaged value must never stop the diary from loading.
      return const [];
    }
  }

  @override
  String toSql(List<BagShare> value) => jsonEncode([
    for (final share in value) {'bagId': share.bagId, 'grams': share.grams},
  ]);
}
