import 'package:brewshare/features/brews/domain/brew_method.dart';
import 'package:brewshare/features/brews/domain/flavor_tag.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FlavorTag', () {
    test('every tag has a label', () {
      for (final tag in FlavorTag.values) {
        expect(tag.label, isNotEmpty, reason: tag.name);
      }
    });

    test('labels are unique, so two chips never read the same', () {
      final labels = FlavorTag.values.map((t) => t.label).toList();
      expect(labels.toSet(), hasLength(labels.length));
    });

    test('saved names stay stable', () {
      // Renaming one of these would lose the tag from saved brews.
      expect(FlavorTag.citrus.name, 'citrus');
      expect(FlavorTag.stoneFruit.name, 'stoneFruit');
      expect(FlavorTag.winey.name, 'winey');
      expect(FlavorTag.grassy.name, 'grassy');
      expect(FlavorTag.umami.name, 'umami');
    });

    test('the coffee tags come first, tea-only ones are added at the end', () {
      expect(
        FlavorTag.values.take(19).toSet(),
        flavorTagsFor(DrinkKind.coffee).toSet(),
        reason: 'the 19 coffee tags keep their place',
      );
      expect(FlavorTag.values.skip(19), [
        FlavorTag.grassy,
        FlavorTag.seaweed,
        FlavorTag.vegetal,
        FlavorTag.orchid,
        FlavorTag.malty,
        FlavorTag.woody,
        FlavorTag.mineral,
        FlavorTag.umami,
      ]);
    });

    test('every tag is offered for some drink', () {
      final offered = {
        for (final kind in DrinkKind.values) ...flavorTagsFor(kind),
      };
      expect(offered, FlavorTag.values.toSet());
    });
  });

  group('flavorGroupsFor coffee', () {
    final groups = flavorGroupsFor(DrinkKind.coffee);

    test('is unchanged: the same groups, in the same order', () {
      expect(groups.keys, [
        FlavorGroup.fruity,
        FlavorGroup.sweet,
        FlavorGroup.nutty,
        FlavorGroup.floral,
        FlavorGroup.roasty,
        FlavorGroup.other,
      ]);
      expect(groups[FlavorGroup.fruity], [
        FlavorTag.citrus,
        FlavorTag.berry,
        FlavorTag.stoneFruit,
        FlavorTag.tropical,
      ]);
      expect(groups[FlavorGroup.other], [
        FlavorTag.spicy,
        FlavorTag.earthy,
        FlavorTag.winey,
      ]);
    });

    test('offers no tea-only tags', () {
      final tags = flavorTagsFor(DrinkKind.coffee);
      expect(tags, isNot(contains(FlavorTag.grassy)));
      expect(tags, isNot(contains(FlavorTag.umami)));
      expect(tags, hasLength(19));
    });
  });

  group('flavorGroupsFor tea', () {
    final groups = flavorGroupsFor(DrinkKind.tea);

    test('has its own groups, starting with vegetal', () {
      expect(groups.keys, [
        FlavorGroup.vegetal,
        FlavorGroup.floral,
        FlavorGroup.fruity,
        FlavorGroup.sweet,
        FlavorGroup.roasty,
        FlavorGroup.earthy,
      ]);
      expect(groups[FlavorGroup.vegetal], [
        FlavorTag.grassy,
        FlavorTag.seaweed,
        FlavorTag.vegetal,
      ]);
      expect(groups[FlavorGroup.earthy], [
        FlavorTag.woody,
        FlavorTag.mineral,
        FlavorTag.earthy,
        FlavorTag.umami,
      ]);
    });

    test('shares tags with coffee rather than copying them', () {
      final tea = flavorTagsFor(DrinkKind.tea).toSet();
      final coffee = flavorTagsFor(DrinkKind.coffee).toSet();
      expect(tea.intersection(coffee), {
        FlavorTag.floral,
        FlavorTag.jasmine,
        FlavorTag.citrus,
        FlavorTag.stoneFruit,
        FlavorTag.berry,
        FlavorTag.honey,
        FlavorTag.caramel,
        FlavorTag.toasty,
        FlavorTag.smoky,
        FlavorTag.nutty,
        FlavorTag.earthy,
      });
    });

    test('leaves out coffee-only tags like chocolate', () {
      final tags = flavorTagsFor(DrinkKind.tea);
      expect(tags, isNot(contains(FlavorTag.chocolate)));
      expect(tags, isNot(contains(FlavorTag.winey)));
    });
  });

  group('for every drink', () {
    for (final kind in DrinkKind.values) {
      test('${kind.name}: every group has tags and no tag repeats', () {
        final groups = flavorGroupsFor(kind);
        for (final MapEntry(key: group, value: tags) in groups.entries) {
          expect(tags, isNotEmpty, reason: group.label);
        }
        final all = flavorTagsFor(kind);
        expect(all.toSet(), hasLength(all.length));
        expect(all.length, inInclusiveRange(15, 25));
      });

      test('${kind.name}: flavorTagsFor lists the groups in order', () {
        expect(flavorTagsFor(kind), [
          for (final tags in flavorGroupsFor(kind).values) ...tags,
        ]);
      });
    }
  });
}
