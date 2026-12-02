import 'package:brewshare/core/database/app_database.dart';
import 'package:brewshare/features/brews/data/drift_brew_repository.dart';
import 'package:brewshare/features/brews/domain/brew_cleanup.dart';
import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_brew_repository.dart';

void main() {
  final now = DateTime(2026, 12, 31, 12);

  test('deleted brews are kept for 30 days', () {
    expect(deletedBrewRetention, const Duration(days: 30));
  });

  group('purgeExpiredDeletions', () {
    test('asks the repository to purge everything deleted before now minus 30 days', () async {
      final repo = SpyBrewRepository();

      await purgeExpiredDeletions(repo, now);

      expect(repo.purgeCutoffs, [now.subtract(const Duration(days: 30))]);
    });

    test('uses a custom retention when given', () async {
      final repo = SpyBrewRepository();

      await purgeExpiredDeletions(
        repo,
        now,
        retention: const Duration(days: 7),
      );

      expect(repo.purgeCutoffs, [now.subtract(const Duration(days: 7))]);
    });

    test('returns how many were removed', () async {
      final repo = SpyBrewRepository(purgeResult: 4);

      expect(await purgeExpiredDeletions(repo, now), 4);
    });

    group('against a real database', () {
      late AppDatabase db;
      late DateTime clock;
      late DriftBrewRepository repo;

      setUp(() {
        db = AppDatabase(NativeDatabase.memory());
        clock = now;
        repo = DriftBrewRepository(db, now: () => clock);
      });
      tearDown(() => db.close());

      Future<void> addDeletedDaysAgo(String id, int days) async {
        clock = now.subtract(Duration(days: days));
        await repo.add(
          Brew(
            id: id,
            brewedAt: clock,
            doseG: 18,
            details: EspressoDetails(yieldG: 36),
          ),
        );
        await repo.delete(id);
      }

      Future<List<String>> storedIds() async =>
          (await db.select(db.brews).get()).map((r) => r.id).toList()..sort();

      test(
        'removes brews deleted over 30 days ago and keeps newer ones',
        () async {
          await addDeletedDaysAgo('31-days', 31);
          await addDeletedDaysAgo('45-days', 45);
          await addDeletedDaysAgo('29-days', 29);
          await addDeletedDaysAgo('yesterday', 1);
          clock = now;
          await repo.add(
            Brew(
              id: 'live',
              brewedAt: now,
              doseG: 18,
              details: EspressoDetails(yieldG: 36),
            ),
          );

          final removed = await purgeExpiredDeletions(repo, now);

          expect(removed, 2);
          expect(await storedIds(), ['29-days', 'live', 'yesterday']);
        },
      );

      test('running it twice removes nothing the second time', () async {
        await addDeletedDaysAgo('old', 60);

        expect(await purgeExpiredDeletions(repo, now), 1);
        expect(await purgeExpiredDeletions(repo, now), 0);
      });
    });
  });
}
