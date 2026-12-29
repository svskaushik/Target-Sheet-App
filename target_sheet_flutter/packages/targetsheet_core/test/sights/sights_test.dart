import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('snapToClicks', () {
    test('snaps to the nearest click', () {
      expect(snapToClicks(-2.4375, 4), -2.5);
      expect(snapToClicks(11.0625, 4), 11.0);
      expect(snapToClicks(1.3, 2), 1.5);
      expect(snapToClicks(1.3, 8), 1.25);
      expect(snapToClicks(1.3, 12), closeTo(16 / 12, 1e-12));
    });

    test('rounds halves away from zero', () {
      expect(snapToClicks(0.125, 4), 0.25);
      expect(snapToClicks(-0.125, 4), -0.25);
    });
  });

  group('correctedOf', () {
    test('manual: elevation 12, 1 MOA high, corrects to 11', () {
      expect(
        correctedOf(shot(elev: 12, y: 1), mm600y)!.elev,
        closeTo(11, 1e-9),
      );
    });

    test('manual: 1L, 1 MOA right, corrects to 2L', () {
      expect(
        correctedOf(shot(wind: -1, x: 1), mm600y)!.wind,
        closeTo(-2, 1e-9),
      );
    });

    test('worked series', () {
      const expected = [
        (-2.0, 11.0),
        (-2.5, 11.25),
        (-2.5, 11.0),
        (-1.0, 11.0),
        (-2.75, 11.0),
      ];
      for (final (i, s) in workedShots().indexed) {
        final c = correctedOf(s, mm600y)!;
        expect(c.wind, closeTo(expected[i].$1, 1e-9), reason: 'wind $i');
        expect(c.elev, closeTo(expected[i].$2, 1e-9), reason: 'elev $i');
      }
    });

    test('is null without a position or a setting', () {
      expect(correctedOf(shot(x: null, y: null), mm600y), isNull);
      expect(correctedOf(shot(wind: null), mm600y), isNull);
      expect(correctedOf(shot(elev: null), mm600y), isNull);
    });
  });

  group('suggestedSetting', () {
    test('worked series: 2.5L and 11', () {
      final s = suggestedSetting(series(workedShots()))!;
      expect(s.rawWind, closeTo(-2.4375, 1e-6));
      expect(s.rawElev, closeTo(11.0625, 1e-6));
      expect(s.wind, -2.5);
      expect(s.elev, 11.0);
      expect(s.shots, 4);
    });

    test("snaps to the series' clicks", () {
      final s = suggestedSetting(series(workedShots(), clicksPerMoa: 12))!;
      expect(s.wind, closeTo(-29 / 12, 1e-9));
      expect(s.elev, closeTo(133 / 12, 1e-9));
    });

    test('ignores the current sight', () {
      final a = suggestedSetting(series(workedShots()));
      final b = suggestedSetting(
        series(workedShots(), currentWindMoa: 6, currentElevMoa: 40),
      );
      expect(b, a);
    });

    test('does not change after it is applied', () {
      final first = suggestedSetting(series(workedShots()))!;
      final applied = series(
        workedShots(),
        currentWindMoa: first.wind,
        currentElevMoa: first.elev,
      );
      expect(suggestedSetting(applied), first);
    });

    test('needs two included shots', () {
      expect(suggestedSetting(series([])), isNull);
      expect(suggestedSetting(series([shot()])), isNull);
      expect(suggestedSetting(series([shot(), shot(excluded: true)])), isNull);
      expect(suggestedSetting(series([shot(), shot()]))!.shots, 2);
    });

    test('skips excluded, unplaced and null-setting shots', () {
      final s = suggestedSetting(
        series([
          shot(elev: 10),
          shot(elev: 11),
          shot(elev: 30, excluded: true),
          shot(elev: 30, x: null, y: null),
          shot(elev: null),
          shot(elev: 30, wind: null),
        ]),
      )!;
      expect(s.shots, 2);
      expect(s.rawElev, closeTo(10.5, 1e-9));
    });

    test('counts sighters and extra sighters', () {
      final s = suggestedSetting(
        series([
          shot(kind: ShotKind.sighter),
          shot(kind: ShotKind.extraSighter),
        ]),
      )!;
      expect(s.shots, 2);
    });
  });
}
