import 'package:brewshare/core/cleanup/retention.dart';
import 'package:brewshare/features/brews/domain/brew_cleanup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('deleted data is kept for 30 days', () {
    expect(deletedDataRetention, const Duration(days: 30));
  });

  test('brews use the shared retention', () {
    expect(deletedBrewRetention, deletedDataRetention);
  });
}
