import 'package:brewshare/core/clock/clock_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults to the real current time', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final before = DateTime.now();
    final now = container.read(nowProvider)();
    final after = DateTime.now();

    expect(now.isBefore(before), isFalse);
    expect(now.isAfter(after), isFalse);
  });

  test('can be overridden with a fixed time', () {
    final fixed = DateTime(2026, 12, 1, 9);
    final container = ProviderContainer(
      overrides: [nowProvider.overrideWithValue(() => fixed)],
    );
    addTearDown(container.dispose);

    expect(container.read(nowProvider)(), fixed);
  });
}
