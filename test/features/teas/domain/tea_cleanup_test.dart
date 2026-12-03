import 'package:brewshare/features/teas/domain/tea_cleanup.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_tea_repository.dart';

void main() {
  final now = DateTime(2026, 12, 31, 12);

  test('purges teas deleted before now minus 30 days', () async {
    final repo = SpyTeaRepository();

    await purgeExpiredDeletedTeas(repo, now);

    expect(repo.purgeCutoffs, [now.subtract(const Duration(days: 30))]);
  });

  test('uses a custom retention when given', () async {
    final repo = SpyTeaRepository();

    await purgeExpiredDeletedTeas(
      repo,
      now,
      retention: const Duration(days: 7),
    );

    expect(repo.purgeCutoffs, [now.subtract(const Duration(days: 7))]);
  });

  test('returns how many were removed', () async {
    expect(
      await purgeExpiredDeletedTeas(SpyTeaRepository(purgeResult: 5), now),
      5,
    );
  });
}
