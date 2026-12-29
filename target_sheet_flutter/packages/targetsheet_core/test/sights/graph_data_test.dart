import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('graphData', () {
    test('worked series, elevation', () {
      final g = graphData(series(workedShots()), GraphAxis.elevation);
      expect(g.points.map((p) => p.slot), [0, 1, 2, 3, 4]);
      expect(g.points.map((p) => p.label), ['A', 'B', '1', '2', '3']);
      expect(g.points.map((p) => p.joined), [true, true, true, false, true]);
      const values = [11.0, 11.25, 11.0, 11.0, 11.0];
      for (final (i, p) in g.points.indexed) {
        expect(p.valueMoa, closeTo(values[i], 1e-6));
      }
      expect(g.meanMoa, closeTo(11.0625, 1e-6));
      expect(g.centreMoa, 11);
    });

    test('worked series, wind', () {
      final g = graphData(series(workedShots()), GraphAxis.wind);
      const values = [-2.0, -2.5, -2.5, -1.0, -2.75];
      for (final (i, p) in g.points.indexed) {
        expect(p.valueMoa, closeTo(values[i], 1e-6));
      }
      expect(g.meanMoa, closeTo(-2.4375, 1e-6));
      expect(g.centreMoa, -2);
    });

    test('centres on the first included shot, to a whole MOA', () {
      final s = series([
        shot(elev: 20, excluded: true),
        shot(elev: 32.75),
        shot(elev: 35),
      ]);
      expect(graphData(s, GraphAxis.elevation).centreMoa, 33);
    });

    test(
      'a shot without a corrected value keeps its slot but has no point',
      () {
        final s = series([shot(), shot(elev: null), shot()]);
        final g = graphData(s, GraphAxis.wind);
        expect(g.points.map((p) => p.slot), [0, 2]);
        expect(g.points.map((p) => p.label), ['1', '3']);
      },
    );

    test('has no mean without an included shot', () {
      final empty = graphData(series([]), GraphAxis.elevation);
      expect(empty.points, isEmpty);
      expect(empty.meanMoa, isNull);
      expect(empty.centreMoa, 0);

      final excluded = graphData(
        series([shot(elev: 32, excluded: true)]),
        GraphAxis.elevation,
      );
      expect(excluded.meanMoa, isNull);
      expect(excluded.centreMoa, 32);
    });

    test('has room for the whole format plus extras', () {
      expect(graphData(series([]), GraphAxis.wind).slots, 12);
      expect(
        graphData(
          series([], convertibleSighters: 1, countingShots: 20),
          GraphAxis.wind,
        ).slots,
        21,
      );
      final extras = series([
        shot(kind: ShotKind.extraSighter),
        shot(kind: ShotKind.extraSighter),
      ], countingShots: 15);
      expect(graphData(extras, GraphAxis.wind).slots, 19);
    });

    test('has room for more shots than the format', () {
      final s = series(
        [shot(), shot(), shot()],
        convertibleSighters: 0,
        countingShots: 2,
      );
      expect(graphData(s, GraphAxis.wind).slots, 3);
    });
  });

  group('orientation', () {
    double offset(Shot s, GraphAxis axis) => graphOffsetMoa(
      axis,
      graphData(series([s]), axis).points.single.valueMoa,
      11,
    );

    test('a shot 1 MOA high is higher up (smaller pixel y)', () {
      expect(
        offset(shot(elev: 11, y: 1), GraphAxis.elevation),
        lessThan(offset(shot(elev: 11), GraphAxis.elevation)),
      );
    });

    test('a shot 1 MOA right is further right (larger pixel x)', () {
      expect(
        offset(shot(wind: 11, x: 1), GraphAxis.wind),
        greaterThan(offset(shot(wind: 11), GraphAxis.wind)),
      );
    });

    test('offset from the centre', () {
      expect(graphOffsetMoa(GraphAxis.elevation, 12, 11), 1);
      expect(graphOffsetMoa(GraphAxis.wind, -3, -2), 1);
    });
  });
}
