/// Point, zone, total and corrected value together. Expected values come from
/// the rulebook tables and docs/spec/02-domain-rules.md.
library;

import 'dart:math' as math;

import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

import '../model/fixtures.dart';
import 'audit_faces.dart';

const _gauge = 7.82;

/// A shot as the app would store it: zone computed from the position.
Shot _shot(
  int seq,
  TargetFace face,
  double x,
  double y, {
  ShotKind kind = ShotKind.scoring,
  double wind = 0,
  double elev = 10,
  String? signalled,
  bool excluded = false,
}) => Shot(
  id: 'shot $seq',
  createdAt: t,
  updatedAt: t,
  seriesId: 'series',
  seq: seq,
  kind: kind,
  xMm: x,
  yMm: y,
  computedZone: computeZone(ModelPoint(x, y), face, _gauge),
  signalledZone: signalled,
  windMoa: wind,
  elevMoa: elev,
  excludedFromGroup: excluded,
);

Series _series(
  TargetFace face,
  List<Shot> shots, {
  Conversion? conversion = Conversion.none,
}) => fullSeries().copyWith(
  faceId: face.id,
  distanceValue: face.distance.value,
  distanceUnit: face.distance.unit,
  gaugeMm: _gauge,
  clicksPerMoa: 4,
  convertibleSighters: 2,
  countingShots: 10,
  conversion: () => conversion,
  sightersDone: true,
  shots: shots,
);

/// 02 section 1.
double _mmPerMoa(Distance d) =>
    d.value *
    (d.unit == DistanceUnit.yd ? 0.9144 : 1) *
    1000 *
    math.tan(math.pi / 180 / 60);

void main() {
  group('every face, at and just past each rulebook ring', () {
    for (final a in auditFaces) {
      test(a.id, () {
        final face = faceById(a.id)!;
        final scale = a.table.unit == Unit.inch ? 25.4 : 1.0;
        // 30 degrees above horizontal stays inside every frame (02 section 3.1).
        const angle = math.pi / 6;
        const keys = ['V', '5', '4', '3', '2', '1'];
        for (var i = 0; i < 5; i++) {
          final limit = a.table.rings[i] * scale / 2 + _gauge / 2;
          String at(double r) => computeZone(
            ModelPoint(r * math.cos(angle), r * math.sin(angle)),
            face,
            _gauge,
          );
          expect(at(limit), keys[i]);
          expect(at(limit + 0.01), keys[i + 1]);
        }
        expect(
          computeZone(ModelPoint(a.frameWidthMm / 2 + 0.01, 0), face, _gauge),
          'M',
        );
      });
    }
  });

  group('every face, point to total and corrected value', () {
    for (final a in auditFaces) {
      test(a.id, () {
        final face = faceById(a.id)!;
        final scale = a.table.unit == Unit.inch ? 25.4 : 1.0;
        final radii = [for (final d in a.table.rings) d * scale / 2];
        // One shot in each ring, one outer hit and one off the frame.
        final xs = [
          0.0,
          (radii[0] + radii[1]) / 2 + _gauge / 2,
          (radii[1] + radii[2]) / 2 + _gauge / 2,
          (radii[2] + radii[3]) / 2 + _gauge / 2,
          (radii[3] + radii[4]) / 2 + _gauge / 2,
        ];
        final shots = [
          for (var i = 0; i < 5; i++) _shot(i, face, xs[i], 0),
          // A corner is outside the 2 ring of every face and inside the frame.
          _shot(5, face, a.frameWidthMm / 2 - 1, a.frameHeightMm / 2 - 1),
          _shot(6, face, a.frameWidthMm, 0),
        ];
        expect(shots.map((s) => s.computedZone), [
          'V',
          '5',
          '4',
          '3',
          '2',
          '1',
          'M',
        ]);
        expect(totalOf(_series(face, shots)), (points: 20, v: 1, fired: 7));

        // Two shots 1 MOA right and 1 MOA low, fired on 0 and 10.
        final moa = _mmPerMoa(face.distance);
        final pair = [_shot(0, face, moa, -moa), _shot(1, face, moa, -moa)];
        final suggested = suggestedSetting(_series(face, pair))!;
        expect(suggested.rawWind, closeTo(-1, 1e-9));
        expect(suggested.rawElev, closeTo(11, 1e-9));
        expect((suggested.wind, suggested.elev), (-1, 11));
      });
    }
  });

  group('02 section 6.2 series from positions', () {
    const mmPerMoa = 159.59291;
    final face = faceById('icfra-tr-600y@2024')!;
    Shot at(
      int seq,
      ShotKind kind,
      double wind,
      double elev,
      double x,
      double y, {
      String? signalled,
      bool excluded = false,
    }) => _shot(
      seq,
      face,
      x * mmPerMoa,
      y * mmPerMoa,
      kind: kind,
      wind: wind,
      elev: elev,
      signalled: signalled,
      excluded: excluded,
    );
    List<Shot> worked({String? signalledOnShot2}) => [
      at(0, ShotKind.sighter, -1, 12, 1, 1),
      at(1, ShotKind.sighter, -2, 11, 0.5, -0.25),
      at(2, ShotKind.scoring, -2.5, 11.25, 0, 0.25),
      at(
        3,
        ShotKind.scoring,
        -2.5,
        11,
        -1.5,
        0,
        excluded: true,
        signalled: signalledOnShot2,
      ),
      at(4, ShotKind.scoring, -2.5, 11, 0.25, 0),
    ];

    test('zones and corrected values', () {
      final shots = worked();
      expect(shots.map((s) => s.computedZone), ['4', '5', 'V', '4', 'V']);
      const expected = [
        (-2.0, 11.0),
        (-2.5, 11.25),
        (-2.5, 11.0),
        (-1.0, 11.0),
        (-2.75, 11.0),
      ];
      for (var i = 0; i < 5; i++) {
        final c = correctedOf(shots[i], face.distance.mmPerMoa)!;
        expect(c.wind, closeTo(expected[i].$1, 1e-4));
        expect(c.elev, closeTo(expected[i].$2, 1e-4));
      }
    });

    test('totals under each conversion; the excluded shot still scores', () {
      ({int points, int v, int fired}) total(Conversion c) =>
          totalOf(_series(face, worked(), conversion: c));
      expect(total(Conversion.none), (points: 14, v: 2, fired: 3));
      expect(total(Conversion.last), (points: 19, v: 2, fired: 4));
      expect(total(Conversion.both), (points: 23, v: 2, fired: 5));
    });

    test('a signalled value changes the total, not the suggestion', () {
      final s = _series(face, worked(signalledOnShot2: '5'));
      expect(totalOf(s), (points: 15, v: 2, fired: 3));
      final suggested = suggestedSetting(s)!;
      expect(suggested.rawWind, closeTo(-2.4375, 1e-4));
      expect(suggested.rawElev, closeTo(11.0625, 1e-4));
      expect((suggested.wind, suggested.elev, suggested.shots), (-2.5, 11, 4));
    });
  });
}
