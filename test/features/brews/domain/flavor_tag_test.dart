import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every tag has a label and a group', () {
    for (final tag in FlavorTag.values) {
      expect(tag.label, isNotEmpty);
      expect(FlavorGroup.values, contains(tag.group));
    }
  });

  test('labels are unique, so two chips never read the same', () {
    final labels = FlavorTag.values.map((t) => t.label).toList();
    expect(labels.toSet(), hasLength(labels.length));
  });

  test('there are about 20 tags, and every group has some', () {
    expect(FlavorTag.values.length, inInclusiveRange(15, 25));
    for (final group in FlavorGroup.values) {
      expect(FlavorTag.inGroup(group), isNotEmpty, reason: group.label);
    }
  });

  test('inGroup returns only that group, in list order', () {
    expect(FlavorTag.inGroup(FlavorGroup.fruity), [
      FlavorTag.citrus,
      FlavorTag.berry,
      FlavorTag.stoneFruit,
      FlavorTag.tropical,
    ]);
  });

  test('the groups together cover every tag once', () {
    final all = [for (final g in FlavorGroup.values) ...FlavorTag.inGroup(g)];
    expect(all.toSet(), FlavorTag.values.toSet());
    expect(all, hasLength(FlavorTag.values.length));
  });

  test('saved names stay stable', () {
    // Renaming one of these would lose the tag from saved shots.
    expect(FlavorTag.citrus.name, 'citrus');
    expect(FlavorTag.stoneFruit.name, 'stoneFruit');
    expect(FlavorTag.winey.name, 'winey');
  });
}
