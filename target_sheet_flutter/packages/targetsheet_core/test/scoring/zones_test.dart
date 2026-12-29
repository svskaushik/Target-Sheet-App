import 'dart:math' as math;

import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

/// A face built by hand from docs/spec/02-domain-rules.md section 2.
/// Diameters are V, 5, 4, 3, 2.
TargetFace face(
  String id,
  List<double> diameters,
  double frameWidth,
  double frameHeight,
) => TargetFace(
  id: id,
  body: RuleBody.nraUk,
  distance: const Distance(300, DistanceUnit.yd),
  edition: 'test',
  label: id,
  ruleSource: 'test',
  validFrom: DateTime.utc(2025),
  aimMm: diameters.last,
  frameWidthMm: frameWidth,
  frameHeightMm: frameHeight,
  zones: [
    for (final (i, key) in const ['V', '5', '4', '3', '2'].indexed)
      Zone(
        key: key,
        points: key == 'V' ? 5 : int.parse(key),
        tally: key == 'V' ? Tally.v : Tally.none,
        diameterMm: diameters[i],
      ),
  ],
);

List<double> inches(List<double> d) => [for (final v in d) v * 25.4];

final nraUk1000 = face(
  'nrauk-tr-1000y',
  [351, 585, 1120, 1830, 2440],
  2997,
  1778,
);

/// Each face with the largest distance that still scores V, 5, 4, 3, 2
/// at gauge 7.82 (02 section 3.1).
final fixtures = <(TargetFace, List<double>)>[
  (
    face('nrauk-tr-300y', [78, 130, 260, 390, 560], 900, 920),
    [42.91, 68.91, 133.91, 198.91, 283.91],
  ),
  (
    face('nrauk-tr-500y', [150, 250, 660, 990, 1320], 1778, 1524),
    [78.91, 128.91, 333.91, 498.91, 663.91],
  ),
  (nraUk1000, [179.41, 296.41, 563.91, 918.91, 1223.91]),
  (
    face('icfra-tr-300y', [65, 130, 260, 390, 560], 1200, 1200),
    [36.41, 68.91, 133.91, 198.91, 283.91],
  ),
  (
    face('icfra-tr-1000y', [255, 510, 815, 1120, 1830], 2400, 1800),
    [131.41, 258.91, 411.41, 563.91, 918.91],
  ),
  (
    face('dcra-tr-300y', inches([2.75, 5.5, 11, 16.5, 22]), 1168.4, 1168.4),
    [38.835, 73.76, 143.61, 213.46, 283.31],
  ),
  (
    face('dcra-tr-1000y', inches([12, 24, 48, 72, 96]), 2387.6, 1778),
    [156.31, 308.71, 613.51, 918.31, 1223.11],
  ),
];

/// A point at [r] from the centre, 30 degrees above horizontal.
ModelPoint at30(double r) =>
    ModelPoint(r * math.cos(math.pi / 6), r * math.sin(math.pi / 6));

void main() {
  group('computeZone limits', () {
    const keys = ['V', '5', '4', '3', '2', '1'];
    for (final (f, limits) in fixtures) {
      test(f.id, () {
        for (var i = 0; i < limits.length; i++) {
          expect(computeZone(at30(limits[i]), f, 7.82), keys[i]);
          expect(computeZone(at30(limits[i] + 0.01), f, 7.82), keys[i + 1]);
        }
      });
    }
  });

  group('computeZone frame', () {
    test('is tested before the rings, and the edge is inside', () {
      expect(computeZone(const ModelPoint(0, 889), nraUk1000, 7.82), '3');
      expect(computeZone(const ModelPoint(0, 889.1), nraUk1000, 7.82), 'M');
      expect(computeZone(const ModelPoint(0, -889.1), nraUk1000, 7.82), 'M');
    });

    test('a hit outside the 2 ring scores 1', () {
      expect(computeZone(const ModelPoint(1223.9, 0), nraUk1000, 7.82), '2');
      expect(computeZone(const ModelPoint(1400, 0), nraUk1000, 7.82), '1');
      expect(computeZone(const ModelPoint(1498.5, 0), nraUk1000, 7.82), '1');
      expect(computeZone(const ModelPoint(-1498.6, 0), nraUk1000, 7.82), 'M');
    });

    test('a larger gauge reaches further', () {
      final f = fixtures.first.$1;
      expect(computeZone(at30(43), f, 7.82), '5');
      expect(computeZone(at30(43), f, 8), 'V');
    });
  });

  test('zoneValue', () {
    expect(zoneValue('V'), (points: 5, isV: true));
    for (var points = 1; points <= 5; points++) {
      expect(zoneValue('$points'), (points: points, isV: false));
    }
    expect(zoneValue('M'), (points: 0, isV: false));
  });

  group('defaultGaugeMm', () {
    test('is 7.82 except for DCRA electronic', () {
      for (final body in RuleBody.values) {
        expect(
          defaultGaugeMm(body, TargetSystem.handMarked, bulletMm: 6.7),
          7.82,
        );
        expect(defaultGaugeMm(body, TargetSystem.electronic), 7.82);
      }
      for (final body in [RuleBody.nraUk, RuleBody.icfra]) {
        expect(
          defaultGaugeMm(body, TargetSystem.electronic, bulletMm: 6.7),
          7.82,
        );
      }
    });

    test('is the bullet diameter for DCRA electronic', () {
      expect(
        defaultGaugeMm(RuleBody.dcra, TargetSystem.electronic, bulletMm: 6.7),
        6.7,
      );
    });
  });
}
