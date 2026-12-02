import 'package:brewshare/core/ids/id_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generates UUID v4 strings', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final id = container.read(idGeneratorProvider)();

    expect(
      id,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });

  test('generates a different id each time', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final next = container.read(idGeneratorProvider);

    final ids = {for (var i = 0; i < 100; i++) next()};

    expect(ids, hasLength(100));
  });

  test('can be overridden with fixed ids', () {
    final container = ProviderContainer(
      overrides: [idGeneratorProvider.overrideWithValue(() => 'fixed')],
    );
    addTearDown(container.dispose);

    expect(container.read(idGeneratorProvider)(), 'fixed');
  });
}
