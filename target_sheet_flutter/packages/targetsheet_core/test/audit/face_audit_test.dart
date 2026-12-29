/// The registry against the rulebook transcription in rulebook_tables.dart.
library;

import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

import 'audit_faces.dart';

void main() {
  test('the registry holds exactly the audited faces', () {
    expect(auditFaces, hasLength(35));
    expect(
      currentFaces().map((f) => f.id),
      unorderedEquals(auditFaces.map((a) => a.id)),
    );
  });

  for (final a in auditFaces) {
    test(a.id, () {
      final face = faceById(a.id)!;
      final scale = a.table.unit == Unit.inch ? 25.4 : 1.0;
      expect(face.body, a.body);
      expect(face.distance, a.distance);
      expect(face.aimMm, closeTo(a.table.aimingMark! * scale, 1e-9));
      expect(face.frameWidthMm, closeTo(a.frameWidthMm, 1e-9));
      expect(face.frameHeightMm, closeTo(a.frameHeightMm, 1e-9));
      expect(face.zones.map((z) => z.key), ['V', '5', '4', '3', '2']);
      expect(face.zones.map((z) => z.points), [5, 5, 4, 3, 2]);
      expect(face.zones.map((z) => z.tally == Tally.v), [
        true,
        false,
        false,
        false,
        false,
      ]);
      for (var i = 0; i < 5; i++) {
        expect(
          face.zones[i].diameterMm,
          closeTo(a.table.rings[i] * scale, 1e-9),
          reason: 'ring ${face.zones[i].key}',
        );
      }
    });
  }

  // 02 section 2.2 labels the ICFRA set "ICFRA / NRAA", and NRA UK reprints it.
  test('NRAA and NRA UK print the same ICFRA rings', () {
    for (final a in auditFaces.where((a) => a.body == RuleBody.icfra)) {
      final Distance(:value, :unit) = a.distance;
      final yards = unit == DistanceUnit.yd;
      final long = value >= (yards ? 800 : 700);
      final nraaKey = long
          ? (yards ? 'longYards' : 'longMetres')
          : '$value${yards ? 'y' : 'm'}';
      // NRAA lists its super V first.
      expect(nraa[nraaKey]!.rings.skip(1), a.table.rings, reason: a.id);
      expect(nraa[nraaKey]!.aimingMark, a.table.aimingMark, reason: a.id);
    }
    for (final MapEntry(:key, value: table) in nraUkIcfraTr.entries) {
      expect(table.rings, icfraTr[key]!.rings, reason: key);
      expect(table.aimingMark, icfraTr[key]!.aimingMark, reason: key);
    }
  });
}
