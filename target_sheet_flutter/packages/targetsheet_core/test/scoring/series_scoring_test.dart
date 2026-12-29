import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

import '../model/fixtures.dart';

Shot shot(ShotKind kind, String zone) => Shot(
  id: '$kind $zone',
  createdAt: t,
  updatedAt: t,
  seriesId: 'series',
  seq: 0,
  kind: kind,
  computedZone: zone,
);

Shot sighter(String zone) => shot(ShotKind.sighter, zone);
Shot extra(String zone) => shot(ShotKind.extraSighter, zone);
Shot scoring(String zone) => shot(ShotKind.scoring, zone);

Series series({
  int sighters = 2,
  int counting = 10,
  Conversion? conversion,
  bool? done,
  List<Shot> shots = const [],
}) => fullSeries().copyWith(
  convertibleSighters: sighters,
  countingShots: counting,
  conversion: () => conversion,
  sightersDone: done ?? shots.any((s) => s.kind == ShotKind.scoring),
  shots: shots,
);

/// A=V, B=4, then scoring shots 5, V, 3 (02 section 4).
final fixtureShots = [
  sighter('V'),
  sighter('4'),
  scoring('5'),
  scoring('V'),
  scoring('3'),
];

List<String> zones(Series s) => [
  for (final shot in countingShots(s)) shot.computedZone!,
];

void main() {
  group('02 section 4 fixtures', () {
    test('2+10, None', () {
      final s = series(conversion: Conversion.none, shots: fixtureShots);
      expect(zones(s), ['5', 'V', '3']);
      expect(totalOf(s), (points: 13, v: 1, fired: 3));
      expect(nextShotKind(s), ShotKind.scoring);
      expect(shotLabels(s), ['A', 'B', '1', '2', '3']);
    });

    test('2+10, Last', () {
      final s = series(conversion: Conversion.last, shots: fixtureShots);
      expect(zones(s), ['4', '5', 'V', '3']);
      expect(totalOf(s), (points: 17, v: 1, fired: 4));
      expect(nextShotKind(s), ShotKind.scoring);
      expect(shotLabels(s), ['A', '1', '2', '3', '4']);
    });

    test('2+10, Both', () {
      final s = series(conversion: Conversion.both, shots: fixtureShots);
      expect(zones(s), ['V', '4', '5', 'V', '3']);
      expect(totalOf(s), (points: 22, v: 2, fired: 5));
      expect(nextShotKind(s), ShotKind.scoring);
      expect(shotLabels(s), ['1', '2', '3', '4', '5']);
    });

    test('2+4, Both', () {
      final s = series(
        counting: 4,
        conversion: Conversion.both,
        shots: fixtureShots,
      );
      expect(zones(s), ['V', '4', '5', 'V']);
      expect(totalOf(s), (points: 19, v: 2, fired: 4));
      expect(nextShotKind(s), isNull);
      expect(shotLabels(s), ['1', '2', '3', '4', '–']);
    });
  });

  test('a choice not made counts as none', () {
    final s = series(shots: fixtureShots);
    expect(totalOf(s), (points: 13, v: 1, fired: 3));
    expect(shotLabels(s), ['A', 'B', '1', '2', '3']);
  });

  test('one-sighter format, Last converts A', () {
    final s = series(
      sighters: 1,
      conversion: Conversion.last,
      shots: [sighter('4'), scoring('5')],
    );
    expect(zones(s), ['4', '5']);
    expect(shotLabels(s), ['1', '2']);
  });

  test('a lone first sighter of two never counts', () {
    for (final choice in [Conversion.last, Conversion.both]) {
      final s = series(conversion: choice, shots: [sighter('V')]);
      expect(countingShots(s), isEmpty);
      expect(shotLabels(s), ['A']);
    }
  });

  test('extra sighters are labelled S1, S2 and never count', () {
    final s = series(
      conversion: Conversion.both,
      shots: [sighter('V'), sighter('4'), extra('5'), scoring('3'), extra('5')],
    );
    expect(zones(s), ['V', '4', '3']);
    expect(shotLabels(s), ['1', '2', 'S1', '3', 'S2']);
  });

  test('the signalled zone wins over the computed one', () {
    final s = series(
      shots: [
        scoring('3').copyWith(signalledZone: () => 'V'),
        scoring(
          '5',
        ).copyWith(computedZone: () => null, signalledZone: () => 'M'),
      ],
    );
    expect(totalOf(s), (points: 5, v: 1, fired: 2));
  });

  test('an excluded shot still scores', () {
    final s = series(shots: [scoring('5').copyWith(excludedFromGroup: true)]);
    expect(totalOf(s), (points: 5, v: 0, fired: 1));
  });

  group('nextShotKind', () {
    test('asks for the sighters of the format first', () {
      expect(nextShotKind(series(sighters: 0)), ShotKind.scoring);
      expect(nextShotKind(series(sighters: 1)), ShotKind.sighter);
      expect(
        nextShotKind(series(sighters: 1, shots: [sighter('5')])),
        ShotKind.scoring,
      );
      expect(nextShotKind(series()), ShotKind.sighter);
      expect(nextShotKind(series(shots: [sighter('5')])), ShotKind.sighter);
      expect(
        nextShotKind(series(shots: [sighter('5'), sighter('5')])),
        ShotKind.scoring,
      );
    });

    test('extra sighters do not use up sighters', () {
      expect(nextShotKind(series(shots: [extra('5')])), ShotKind.sighter);
    });

    test('skipped sighters are not asked for again', () {
      expect(nextShotKind(series(done: true)), ShotKind.scoring);
      expect(
        nextShotKind(series(done: true, shots: [sighter('5')])),
        ShotKind.scoring,
      );
    });

    test('is null when the counting shots are full', () {
      final s = series(
        sighters: 0,
        counting: 2,
        shots: [scoring('5'), scoring('5')],
      );
      expect(nextShotKind(s), isNull);
    });
  });

  group('conversionOptions', () {
    const none = [Conversion.none];

    test('no convertible sighters', () {
      expect(conversionOptions(series(sighters: 0)), none);
    });

    test('one-sighter format', () {
      expect(conversionOptions(series(sighters: 1)), none);
      expect(conversionOptions(series(sighters: 1, shots: [sighter('5')])), [
        Conversion.none,
        Conversion.last,
      ]);
    });

    test('two-sighter format', () {
      expect(conversionOptions(series()), none);
      expect(conversionOptions(series(shots: [sighter('5')])), none);
      expect(
        conversionOptions(series(shots: [sighter('5'), sighter('5')])),
        Conversion.values,
      );
    });

    test('extra sighters cannot be converted', () {
      expect(
        conversionOptions(series(shots: [sighter('5'), extra('5')])),
        none,
      );
    });
  });
}
