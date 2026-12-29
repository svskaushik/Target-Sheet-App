import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

void main() {
  final faces = currentFaces();

  test('35 faces: 6 NRA UK, 15 ICFRA, 14 DCRA', () {
    expect(faces, hasLength(35));
    expect(currentFaces(body: RuleBody.nraUk), hasLength(6));
    expect(currentFaces(body: RuleBody.icfra), hasLength(15));
    expect(currentFaces(body: RuleBody.dcra), hasLength(14));
  });

  test('filters by unit, alone and with a body', () {
    expect(currentFaces(unit: DistanceUnit.m), hasLength(14));
    expect(currentFaces(unit: DistanceUnit.yd), hasLength(21));
    expect(currentFaces(body: RuleBody.nraUk, unit: DistanceUnit.m), isEmpty);
    expect(
      currentFaces(body: RuleBody.dcra, unit: DistanceUnit.m),
      everyElement(
        isA<TargetFace>()
            .having((f) => f.body, 'body', RuleBody.dcra)
            .having((f) => f.distance.unit, 'unit', DistanceUnit.m),
      ),
    );
  });

  test('ids are unique and found by faceById', () {
    expect(faces.map((f) => f.id).toSet(), hasLength(35));
    for (final face in faces) {
      expect(faceById(face.id), same(face));
    }
    expect(faceById('icfra-tr-600y@2024')!.distance.value, 600);
  });

  test('unknown id returns null', () {
    expect(faceById('nrauk-tr-700y@2025'), isNull);
    expect(faceById('icfra-tr-600y@1999'), isNull);
    expect(faceById(''), isNull);
  });

  test('a caller cannot change the registry', () {
    currentFaces().clear();
    expect(currentFaces(), hasLength(35));
    expect(() => faces.first.zones.clear(), throwsUnsupportedError);
  });

  test('zones run V,5,4,3,2 with diameters increasing outward', () {
    for (final face in faces) {
      expect(face.zones.map((z) => z.key), ['V', '5', '4', '3', '2']);
      expect(face.zones.map((z) => z.points), [5, 5, 4, 3, 2]);
      expect(face.zones.map((z) => z.tally), [
        Tally.v,
        Tally.none,
        Tally.none,
        Tally.none,
        Tally.none,
      ], reason: face.id);
      for (var i = 1; i < face.zones.length; i++) {
        expect(
          face.zones[i].diameterMm,
          greaterThan(face.zones[i - 1].diameterMm),
          reason: face.id,
        );
      }
    }
  });

  test('edition, first valid date and rule source', () {
    for (final face in faces) {
      final nra = face.body == RuleBody.nraUk;
      expect(face.edition, nra ? '2025' : '2024', reason: face.id);
      expect(face.id, endsWith('@${face.edition}'));
      expect(face.validFrom, DateTime.utc(nra ? 2025 : 2024), reason: face.id);
      expect(face.ruleSource, switch (face.body) {
        RuleBody.nraUk => 'NRA UK Handbook 2026, Appendix V',
        RuleBody.icfra => 'ICFRA TR Technical Rules 2024, Annex T/D',
        RuleBody.dcra => 'DCRA Rulebook 2024, rule 3.01',
      });
    }
    expect(faceById('icfra-tr-600y@2024')!.label, 'ICFRA / NRAA 600y');
    expect(faceById('nrauk-tr-300y@2025')!.label, 'NRA UK 300y');
    expect(faceById('dcra-tr-900m@2024')!.label, 'DCRA 900m');
  });

  // Frame table, docs/spec/02-domain-rules.md section 2.3.
  test('frame sizes', () {
    const frames = <String, (double, double)>{
      'icfra-tr-300y': (1200, 1200),
      'icfra-tr-300m': (1200, 1200),
      'icfra-tr-400y': (1800, 1800),
      'icfra-tr-400m': (1800, 1800),
      'icfra-tr-700y': (1800, 1800),
      'icfra-tr-700m': (2400, 1800),
      'icfra-tr-800y': (2400, 1800),
      'icfra-tr-1000y': (2400, 1800),
      'nrauk-tr-300y': (900, 920),
      'nrauk-tr-500y': (1778, 1524),
      'nrauk-tr-600y': (1778, 1524),
      'nrauk-tr-800y': (2997, 1778),
      'nrauk-tr-1000y': (2997, 1778),
      'dcra-tr-300y': (1168.4, 1168.4),
      'dcra-tr-300m': (1168.4, 1168.4),
      'dcra-tr-400y': (1778, 1778),
      'dcra-tr-600m': (1778, 1778),
      'dcra-tr-700m': (2387.6, 1778),
      'dcra-tr-800y': (2387.6, 1778),
    };
    for (final MapEntry(key: name, value: (w, h)) in frames.entries) {
      final edition = name.startsWith('nrauk') ? '2025' : '2024';
      final face = faceById('$name@$edition')!;
      expect(face.frameWidthMm, w, reason: name);
      expect(face.frameHeightMm, h, reason: name);
    }
  });
}
