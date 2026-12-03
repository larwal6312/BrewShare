import 'package:brewshare/features/brews/domain/brew.dart';
import 'package:brewshare/features/brews/domain/brew_details.dart';
import 'package:brewshare/features/brews/domain/taste.dart';
import 'package:brewshare/features/hints/domain/dial_in_hint.dart';
import 'package:flutter_test/flutter_test.dart';

int _n = 0;

Brew shot(
  Taste? taste, {
  String? id,
  int day = 1,
  double dose = 18,
  double yieldG = 36,
  int? time,
  String? grind,
  double? temp,
  String? basedOn,
}) => Brew(
  id: id ?? 's${++_n}',
  brewedAt: DateTime(2026, 12, day, 8),
  doseG: dose,
  details: EspressoDetails(yieldG: yieldG, shotTimeS: time),
  grindSetting: grind,
  waterTempC: temp,
  taste: taste,
  basedOnBrewId: basedOn,
);

void main() {
  group('no hint', () {
    test('no shots', () {
      expect(dialInHint(const []), isNull);
    });

    test('no shot has a taste', () {
      expect(dialInHint([shot(null), shot(null, day: 2)]), isNull);
    });

    test('the latest shot has a tea taste, which has no rules', () {
      // Can't be picked for a shot in the app, but must never crash.
      expect(dialInHint([shot(Taste.astringent)]), isNull);
      expect(
        dialInHint([shot(Taste.sour), shot(Taste.strong, day: 2)]),
        isNull,
      );
    });
  });

  group('balanced', () {
    test('says keep it', () {
      final hint = dialInHint([shot(Taste.balanced, id: 'a')])!;

      expect(hint.message, 'Last shot was balanced. Repeat it to lock it in.');
      expect(hint.forBrewId, 'a');
      expect(hint.alsoTry, isEmpty);
      expect(hint.alsoTryText, isNull);
    });

    test('is judged on the latest shot, not an older sour one', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1),
        shot(Taste.balanced, day: 2, id: 'latest'),
      ])!;

      expect(hint.taste, Taste.balanced);
      expect(hint.forBrewId, 'latest');
    });
  });

  group('first suggestion', () {
    test('sour: finer grind, then a longer shot or hotter brew', () {
      final hint = dialInHint([shot(Taste.sour)])!;

      expect(hint.message, 'Last shot was sour. Try a finer grind.');
      expect(hint.alsoTry, [Lever.longerShot, Lever.hotterBrew]);
      expect(hint.alsoTryText, 'Or try a longer shot or a hotter brew.');
    });

    test('bitter: coarser grind, then shorter shot or cooler brew', () {
      final hint = dialInHint([shot(Taste.bitter)])!;

      expect(hint.message, 'Last shot was bitter. Try a coarser grind.');
      expect(hint.alsoTry, [Lever.shorterShot, Lever.coolerBrew]);
    });

    test('weak: finer grind, then a higher dose', () {
      final hint = dialInHint([shot(Taste.weak)])!;

      expect(hint.message, 'Last shot was weak. Try a finer grind.');
      expect(hint.alsoTry, [Lever.higherDose]);
      expect(hint.alsoTryText, 'Or try a higher dose.');
    });
  });

  group('which shots count', () {
    test('uses the newest shot whatever order they come in', () {
      final newest = shot(Taste.bitter, day: 5, id: 'new');
      final hint = dialInHint([
        shot(Taste.sour, day: 2),
        newest,
        shot(Taste.sour, day: 3),
      ])!;

      expect(hint.forBrewId, 'new');
      expect(hint.taste, Taste.bitter);
    });

    test('skips newer shots that have no taste', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, id: 'tasted'),
        shot(null, day: 4),
      ])!;

      expect(hint.forBrewId, 'tasted');
    });

    test('only looks at the last 3 tasted shots', () {
      // Sour with the same grind change 5 times in a row would be "tried" if
      // the shot 4 days ago were seen; it is outside the window of 3.
      expect(hintLookback, 3);
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '20'),
        shot(Taste.sour, day: 2, grind: '19'),
        shot(Taste.sour, day: 3, grind: '19'),
      ])!;

      expect(hint.message, contains('Try a finer grind'));
    });
  });

  group('skipping what was already tried', () {
    test('a changed grind and still sour moves on to a longer shot', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '14'),
        shot(Taste.sour, day: 2, grind: '12'),
      ])!;

      expect(
        hint.message,
        'Still sour. You already tried a finer grind, so try a longer shot.',
      );
      expect(hint.alsoTry, [Lever.hotterBrew]);
    });

    test('the same grind twice is not counted as tried', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '14'),
        shot(Taste.sour, day: 2, grind: '14'),
      ])!;

      expect(hint.message, 'Last shot was sour. Try a finer grind.');
    });

    test('a longer yield counts as a longer shot', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '14', yieldG: 36),
        shot(Taste.sour, day: 2, grind: '12', yieldG: 40),
      ])!;

      expect(
        hint.message,
        contains('already tried a finer grind and a longer shot'),
      );
      expect(hint.message, endsWith('so try a hotter brew.'));
    });

    test('a longer time counts as a longer shot', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '14', time: 24),
        shot(Taste.sour, day: 2, grind: '12', time: 28),
      ])!;

      expect(hint.message, contains('a longer shot'));
    });

    test('a shorter shot does not count as trying a longer one', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '14', yieldG: 40),
        shot(Taste.sour, day: 2, grind: '12', yieldG: 36),
      ])!;

      expect(
        hint.message,
        'Still sour. You already tried a finer grind, so try a longer shot.',
      );
    });

    test('bitter: a cooler brew counts when the temperature dropped', () {
      final hint = dialInHint([
        shot(Taste.bitter, day: 1, grind: '14', temp: 94),
        shot(Taste.bitter, day: 2, grind: '16', temp: 92),
      ])!;

      expect(hint.message, contains('a coarser grind and a cooler brew'));
      expect(hint.message, endsWith('so try a shorter shot.'));
    });

    test('a missing temperature is never counted as a change', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '14', temp: 93),
        shot(Taste.sour, day: 2, grind: '12'),
      ])!;

      expect(hint.message, isNot(contains('hotter')));
      expect(hint.alsoTry, [Lever.hotterBrew]);
    });

    test('weak: both fixes tried means the usual changes are used up', () {
      final hint = dialInHint([
        shot(Taste.weak, day: 1, grind: '14', dose: 17),
        shot(Taste.weak, day: 2, grind: '12', dose: 18),
      ])!;

      expect(hint.message, startsWith('Still weak after the usual changes.'));
    });

    test('weak: a higher dose alone moves on to a finer grind', () {
      final hint = dialInHint([
        shot(Taste.weak, day: 1, grind: '14', dose: 17),
        shot(Taste.weak, day: 2, grind: '14', dose: 18),
      ])!;

      expect(
        hint.message,
        'Still weak. You already tried a higher dose, so try a finer grind.',
      );
    });

    test('everything tried: says to check the beans', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '14', yieldG: 36, temp: 92),
        shot(Taste.sour, day: 2, grind: '12', yieldG: 40, temp: 94),
      ])!;

      expect(
        hint.message,
        'Still sour after the usual changes. Check how fresh the beans are, or try a new bag.',
      );
      expect(hint.alsoTry, isEmpty);
    });

    test(
      'a different taste before is a new problem, so nothing is skipped',
      () {
        final hint = dialInHint([
          shot(Taste.bitter, day: 1, grind: '14'),
          shot(Taste.sour, day: 2, grind: '12'),
        ])!;

        expect(hint.message, 'Last shot was sour. Try a finer grind.');
      },
    );

    test('compares with the shot it was repeated from, if there is one', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, id: 'origin', grind: '14'),
        shot(Taste.sour, day: 2, id: 'other', grind: '10'),
        shot(Taste.sour, day: 3, grind: '14', basedOn: 'origin'),
      ])!;

      // Same grind as the shot it came from: not tried, even though it
      // differs from the shot just before it.
      expect(hint.message, 'Last shot was sour. Try a finer grind.');
    });

    test('a repeat whose original is gone falls back to the previous shot', () {
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '14'),
        shot(Taste.sour, day: 2, grind: '12', basedOn: 'deleted'),
      ])!;

      expect(hint.message, contains('already tried a finer grind'));
    });
  });

  group('DialInHint', () {
    const a = DialInHint(
      forBrewId: 'x',
      taste: Taste.sour,
      message: 'm',
      alsoTry: [Lever.longerShot],
    );

    test('equality covers every part', () {
      expect(
        a,
        const DialInHint(
          forBrewId: 'x',
          taste: Taste.sour,
          message: 'm',
          alsoTry: [Lever.longerShot],
        ),
      );
      expect(
        a,
        isNot(
          const DialInHint(
            forBrewId: 'y',
            taste: Taste.sour,
            message: 'm',
            alsoTry: [Lever.longerShot],
          ),
        ),
      );
      expect(
        a,
        isNot(
          const DialInHint(
            forBrewId: 'x',
            taste: Taste.bitter,
            message: 'm',
            alsoTry: [Lever.longerShot],
          ),
        ),
      );
      expect(
        a,
        isNot(
          const DialInHint(
            forBrewId: 'x',
            taste: Taste.sour,
            message: 'n',
            alsoTry: [Lever.longerShot],
          ),
        ),
      );
      expect(
        a,
        isNot(
          const DialInHint(forBrewId: 'x', taste: Taste.sour, message: 'm'),
        ),
      );
      expect(
        a.hashCode,
        const DialInHint(
          forBrewId: 'x',
          taste: Taste.sour,
          message: 'm',
          alsoTry: [Lever.longerShot],
        ).hashCode,
      );
    });
  });

  group('pour-overs are left out', () {
    Brew pourOver(Taste? taste, {int day = 1, String? id}) => Brew(
      id: id ?? 'p${++_n}',
      brewedAt: DateTime(2026, 12, day, 9),
      doseG: 15,
      details: const PourOverDetails(waterG: 250),
      taste: taste,
    );

    test('only pour-overs gives no hint', () {
      expect(
        dialInHint([pourOver(Taste.sour), pourOver(Taste.bitter)]),
        isNull,
      );
    });

    test('a newer pour-over does not hide the last shot\'s hint', () {
      final hint = dialInHint([
        shot(Taste.sour, id: 'shot', day: 1),
        pourOver(Taste.bitter, day: 2),
      ])!;

      expect(hint.forBrewId, 'shot');
      expect(hint.taste, Taste.sour);
      expect(hint.message, 'Last shot was sour. Try a finer grind.');
    });

    test('a pour-over between two shots is not the previous shot', () {
      // Sour, then a sour pour-over, then sour again with a finer grind: the
      // grind change counts as tried against the first shot.
      final hint = dialInHint([
        shot(Taste.sour, day: 1, grind: '14'),
        pourOver(Taste.sour, day: 2),
        shot(Taste.sour, day: 3, grind: '13'),
      ])!;

      expect(hint.message, startsWith('Still sour. You already tried'));
    });
  });
}
