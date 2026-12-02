import 'package:brewshare/features/beans/domain/bean_cleanup.dart';
import 'package:brewshare/features/beans/domain/bean_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _SpyBeanRepository implements BeanRepository {
  _SpyBeanRepository([this.result = 0]);

  final int result;
  final cutoffs = <DateTime>[];

  @override
  Future<int> purgeDeletedBefore(DateTime cutoff) async {
    cutoffs.add(cutoff);
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  final now = DateTime(2026, 12, 31, 12);

  test('purges beans deleted before now minus 30 days', () async {
    final repo = _SpyBeanRepository();

    await purgeExpiredDeletedBeans(repo, now);

    expect(repo.cutoffs, [now.subtract(const Duration(days: 30))]);
  });

  test('uses a custom retention when given', () async {
    final repo = _SpyBeanRepository();

    await purgeExpiredDeletedBeans(
      repo,
      now,
      retention: const Duration(days: 7),
    );

    expect(repo.cutoffs, [now.subtract(const Duration(days: 7))]);
  });

  test('returns how many were removed', () async {
    expect(await purgeExpiredDeletedBeans(_SpyBeanRepository(5), now), 5);
  });
}
